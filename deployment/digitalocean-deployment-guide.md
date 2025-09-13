# CVBioLabs - DigitalOcean Deployment Guide

## Overview
This guide will help you deploy your Flask application to DigitalOcean using a Droplet with MySQL database.

## Prerequisites
- DigitalOcean account
- Domain name (optional but recommended)
- SSH key pair

## Deployment Options

### Option 1: Single Droplet with MySQL (Recommended for small to medium apps)
### Option 2: App Platform + Managed MySQL Database (Recommended for production)

---

## Option 1: Single Droplet Deployment

### Step 1: Create DigitalOcean Droplet

1. **Create Droplet:**
   - OS: Ubuntu 22.04 LTS
   - Size: Basic plan, 2GB RAM, 1 vCPU ($12/month minimum recommended)
   - Add your SSH key
   - Enable monitoring and backups

2. **Connect to your droplet:**
   ```bash
   ssh root@your_droplet_ip
   ```

### Step 2: Server Setup

```bash
# Update system
apt update && apt upgrade -y

# Install required packages
apt install -y python3 python3-pip python3-venv nginx mysql-server redis-server supervisor git ufw

# Install Node.js (for any frontend build tools if needed)
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
apt install -y nodejs

# Secure MySQL installation
mysql_secure_installation
```

### Step 3: MySQL Database Setup

```bash
# Login to MySQL
mysql -u root -p

# Create database and user
CREATE DATABASE cvbiolabs CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'cvbiolabs_user'@'localhost' IDENTIFIED BY 'your_secure_password_here';
GRANT ALL PRIVILEGES ON cvbiolabs.* TO 'cvbiolabs_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

### Step 4: Application Deployment

```bash
# Create application directory
mkdir -p /var/www/cvbiolabs
cd /var/www/cvbiolabs

# Clone your repository (or upload files)
git clone https://github.com/yourusername/cvbiolabs.git .

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Create necessary directories
mkdir -p logs uploads/reports flask_session

# Set proper permissions
chown -R www-data:www-data /var/www/cvbiolabs
chmod -R 755 /var/www/cvbiolabs
chmod -R 777 logs uploads flask_session
```

### Step 5: Environment Configuration

Create production environment file:
```bash
cp .env .env.production
nano .env.production
```

### Step 6: Database Initialization

```bash
# Import database schema
mysql -u cvbiolabs_user -p cvbiolabs < database.sql

# Run production initialization
python3 init_production_db.py
```

### Step 7: Nginx Configuration

```bash
# Remove default nginx config
rm /etc/nginx/sites-enabled/default

# Create new config
nano /etc/nginx/sites-available/cvbiolabs
```

### Step 8: SSL Certificate (Let's Encrypt)

```bash
# Install Certbot
apt install -y certbot python3-certbot-nginx

# Get SSL certificate
certbot --nginx -d yourdomain.com -d www.yourdomain.com
```

### Step 9: Supervisor Configuration

```bash
nano /etc/supervisor/conf.d/cvbiolabs.conf
```

### Step 10: Firewall Setup

```bash
# Configure UFW
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw allow 'Nginx Full'
ufw enable
```

---

## Option 2: DigitalOcean App Platform Deployment

### Step 1: Prepare Application

1. **Create app.yaml for App Platform**
2. **Set up managed MySQL database**
3. **Configure environment variables**

### Step 2: Database Setup

1. **Create Managed MySQL Database:**
   - Go to DigitalOcean Control Panel
   - Create → Databases
   - Choose MySQL 8.0
   - Select appropriate size (Basic $15/month minimum)

2. **Configure Database:**
   - Note connection details
   - Create database `cvbiolabs`
   - Import your schema

### Step 3: Deploy to App Platform

1. **Connect GitHub repository**
2. **Configure build and run commands**
3. **Set environment variables**
4. **Deploy**

---

## Security Considerations

### 1. Environment Variables
- Never commit `.env` files
- Use strong passwords
- Rotate secrets regularly

### 2. Database Security
- Use strong database passwords
- Enable SSL connections
- Regular backups

### 3. Application Security
- Keep dependencies updated
- Monitor logs
- Use HTTPS only

### 4. Server Security
- Regular OS updates
- Fail2ban for SSH protection
- Monitor resource usage

---

## Monitoring and Maintenance

### 1. Log Monitoring
```bash
# Application logs
tail -f /var/www/cvbiolabs/logs/app.log

# Nginx logs
tail -f /var/log/nginx/access.log
tail -f /var/log/nginx/error.log

# System logs
journalctl -u supervisor
```

### 2. Database Backups
```bash
# Create backup script
nano /root/backup_db.sh

# Add to crontab for daily backups
crontab -e
```

### 3. Performance Monitoring
- Monitor CPU and memory usage
- Database performance
- Application response times

---

## Troubleshooting

### Common Issues:
1. **Database connection errors**
2. **Permission issues**
3. **SSL certificate problems**
4. **Memory issues**

### Solutions provided in troubleshooting section...

---

## Cost Estimation

### Single Droplet:
- Droplet (2GB): $12/month
- Backups: $2.40/month
- Total: ~$15/month

### App Platform + Managed DB:
- App Platform: $5/month
- Managed MySQL: $15/month
- Total: ~$20/month

Choose based on your technical expertise and maintenance preferences.