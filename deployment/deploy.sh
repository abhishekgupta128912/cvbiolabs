#!/bin/bash

# CVBioLabs Deployment Script for DigitalOcean
# This script automates the deployment process

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
APP_NAME="cvbiolabs"
APP_DIR="/var/www/$APP_NAME"
VENV_DIR="$APP_DIR/venv"
NGINX_SITE="/etc/nginx/sites-available/$APP_NAME"
SUPERVISOR_CONF="/etc/supervisor/conf.d/$APP_NAME.conf"

# Functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_root() {
    if [[ $EUID -ne 0 ]]; then
        log_error "This script must be run as root"
        exit 1
    fi
}

install_dependencies() {
    log_info "Installing system dependencies..."
    
    apt update
    apt install -y python3 python3-pip python3-venv nginx mysql-server redis-server supervisor git ufw curl
    
    # Install Node.js (optional)
    curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
    apt install -y nodejs
    
    log_success "System dependencies installed"
}

setup_mysql() {
    log_info "Setting up MySQL database..."
    
    # Check if MySQL is running
    systemctl start mysql
    systemctl enable mysql
    
    # Create database and user
    read -p "Enter MySQL root password: " -s mysql_root_password
    echo
    read -p "Enter database password for cvbiolabs_user: " -s db_password
    echo
    
    mysql -u root -p$mysql_root_password <<EOF
CREATE DATABASE IF NOT EXISTS cvbiolabs CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'cvbiolabs_user'@'localhost' IDENTIFIED BY '$db_password';
GRANT ALL PRIVILEGES ON cvbiolabs.* TO 'cvbiolabs_user'@'localhost';
FLUSH PRIVILEGES;
EOF
    
    log_success "MySQL database setup completed"
}

setup_application() {
    log_info "Setting up application..."
    
    # Create application directory
    mkdir -p $APP_DIR
    cd $APP_DIR
    
    # Clone repository or copy files
    if [ -d ".git" ]; then
        log_info "Updating existing repository..."
        git pull origin main
    else
        log_info "Please upload your application files to $APP_DIR"
        read -p "Press enter when files are uploaded..."
    fi
    
    # Create virtual environment
    python3 -m venv $VENV_DIR
    source $VENV_DIR/bin/activate
    
    # Install Python dependencies
    pip install --upgrade pip
    pip install -r requirements.txt
    
    # Create necessary directories
    mkdir -p logs uploads/reports flask_session
    
    # Set permissions
    chown -R www-data:www-data $APP_DIR
    chmod -R 755 $APP_DIR
    chmod -R 777 logs uploads flask_session
    
    log_success "Application setup completed"
}

setup_environment() {
    log_info "Setting up environment configuration..."
    
    if [ ! -f "$APP_DIR/.env.production" ]; then
        log_warning ".env.production not found. Please create it manually."
        cp $APP_DIR/deployment/.env.production $APP_DIR/.env.production
        log_info "Template copied to .env.production - please edit with your values"
        read -p "Press enter when .env.production is configured..."
    fi
    
    # Link production environment
    ln -sf $APP_DIR/.env.production $APP_DIR/.env
    
    log_success "Environment configuration completed"
}

setup_database_schema() {
    log_info "Setting up database schema..."
    
    cd $APP_DIR
    source $VENV_DIR/bin/activate
    
    # Import database schema
    read -p "Enter database password for cvbiolabs_user: " -s db_password
    echo
    mysql -u cvbiolabs_user -p$db_password cvbiolabs < database.sql
    
    # Run production initialization
    python3 init_production_db.py
    
    log_success "Database schema setup completed"
}

setup_nginx() {
    log_info "Setting up Nginx..."
    
    # Copy Nginx configuration
    cp $APP_DIR/deployment/nginx.conf $NGINX_SITE
    
    # Update domain name
    domain_name="cvbiolabs.com"
    sed -i "s/yourdomain.com/$domain_name/g" $NGINX_SITE
    
    # Enable site
    ln -sf $NGINX_SITE /etc/nginx/sites-enabled/
    rm -f /etc/nginx/sites-enabled/default
    
    # Test configuration
    nginx -t
    
    # Restart Nginx
    systemctl restart nginx
    systemctl enable nginx
    
    log_success "Nginx setup completed"
}

setup_supervisor() {
    log_info "Setting up Supervisor..."
    
    # Copy Supervisor configuration
    cp $APP_DIR/deployment/supervisor.conf $SUPERVISOR_CONF
    
    # Update and restart supervisor
    supervisorctl reread
    supervisorctl update
    supervisorctl start $APP_NAME
    
    log_success "Supervisor setup completed"
}

setup_ssl() {
    log_info "Setting up SSL certificate..."
    
    # Install Certbot
    apt install -y certbot python3-certbot-nginx
    
    ssl_domain="cvbiolabs.com"
    
    # Get SSL certificate
    certbot --nginx -d $ssl_domain -d www.$ssl_domain --non-interactive --agree-tos --email admin@$ssl_domain
    
    log_success "SSL certificate setup completed"
}

setup_firewall() {
    log_info "Setting up firewall..."
    
    # Configure UFW
    ufw default deny incoming
    ufw default allow outgoing
    ufw allow ssh
    ufw allow 'Nginx Full'
    ufw --force enable
    
    log_success "Firewall setup completed"
}

setup_monitoring() {
    log_info "Setting up basic monitoring..."
    
    # Create log rotation
    cat > /etc/logrotate.d/cvbiolabs <<EOF
$APP_DIR/logs/*.log {
    daily
    missingok
    rotate 52
    compress
    delaycompress
    notifempty
    create 644 www-data www-data
    postrotate
        supervisorctl restart $APP_NAME
    endscript
}
EOF
    
    # Create backup script
    cat > /root/backup_cvbiolabs.sh <<'EOF'
#!/bin/bash
BACKUP_DIR="/root/backups"
DATE=$(date +%Y%m%d_%H%M%S)
mkdir -p $BACKUP_DIR

# Database backup
mysqldump -u cvbiolabs_user -p cvbiolabs > $BACKUP_DIR/cvbiolabs_db_$DATE.sql

# Application backup
tar -czf $BACKUP_DIR/cvbiolabs_app_$DATE.tar.gz -C /var/www cvbiolabs --exclude=venv --exclude=__pycache__

# Keep only last 7 days of backups
find $BACKUP_DIR -name "cvbiolabs_*" -mtime +7 -delete

echo "Backup completed: $DATE"
EOF
    
    chmod +x /root/backup_cvbiolabs.sh
    
    # Add to crontab
    (crontab -l 2>/dev/null; echo "0 2 * * * /root/backup_cvbiolabs.sh >> /var/log/backup.log 2>&1") | crontab -
    
    log_success "Monitoring setup completed"
}

main() {
    log_info "Starting CVBioLabs deployment..."
    
    check_root
    
    echo "This script will:"
    echo "1. Install system dependencies"
    echo "2. Setup MySQL database"
    echo "3. Setup application"
    echo "4. Configure Nginx"
    echo "5. Setup Supervisor"
    echo "6. Configure SSL"
    echo "7. Setup firewall"
    echo "8. Setup monitoring"
    echo
    read -p "Continue? (y/N): " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_info "Deployment cancelled"
        exit 0
    fi
    
    install_dependencies
    setup_mysql
    setup_application
    setup_environment
    setup_database_schema
    setup_nginx
    setup_supervisor
    setup_ssl
    setup_firewall
    setup_monitoring
    
    log_success "Deployment completed successfully!"
    echo
    echo "Next steps:"
    echo "1. Update DNS records to point to this server"
    echo "2. Test the application at https://www.cvbiolabs.com"
    echo "3. Monitor logs: tail -f $APP_DIR/logs/app.log"
    echo "4. Check application status: supervisorctl status $APP_NAME"
}

# Run main function
main "$@"