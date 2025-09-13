# Quick Deployment Guide for CVBioLabs on DigitalOcean

## 🚀 Quick Start (15 minutes)

### Step 1: Create DigitalOcean Droplet (2 minutes)
```bash
# Create droplet via CLI (optional)
doctl compute droplet create cvbiolabs \
  --image ubuntu-22-04-x64 \
  --size s-2vcpu-2gb \
  --region nyc1 \
  --ssh-keys your-ssh-key-id
```

Or use the web interface:
- **OS**: Ubuntu 22.04 LTS
- **Plan**: Basic, 2GB RAM, 1 vCPU ($12/month)
- **Region**: Choose closest to your users
- **Authentication**: SSH Key

### Step 2: Initial Server Setup (3 minutes)
```bash
# Connect to your droplet
ssh root@YOUR_DROPLET_IP

# Run the automated deployment script
curl -sSL https://raw.githubusercontent.com/yourusername/cvbiolabs/main/deployment/deploy.sh | bash
```

### Step 3: Manual Setup (if automated script not available)
```bash
# Update system
apt update && apt upgrade -y

# Install dependencies
apt install -y python3 python3-pip python3-venv nginx mysql-server redis-server supervisor git ufw

# Secure MySQL
mysql_secure_installation

# Create database
mysql -u root -p
```

```sql
CREATE DATABASE cvbiolabs CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'cvbiolabs_user'@'localhost' IDENTIFIED BY 'your_secure_password';
GRANT ALL PRIVILEGES ON cvbiolabs.* TO 'cvbiolabs_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

### Step 4: Deploy Application (5 minutes)
```bash
# Clone repository
cd /var/www
git clone https://github.com/yourusername/cvbiolabs.git
cd cvbiolabs

# Setup Python environment
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Create directories
mkdir -p logs uploads/reports flask_session

# Set permissions
chown -R www-data:www-data /var/www/cvbiolabs
chmod -R 755 /var/www/cvbiolabs
chmod -R 777 logs uploads flask_session

# Configure environment
cp deployment/.env.production .env
nano .env  # Update with your values

# Initialize database
mysql -u cvbiolabs_user -p cvbiolabs < database.sql
python3 init_production_db.py
```

### Step 5: Configure Services (3 minutes)
```bash
# Configure Nginx
cp deployment/nginx.conf /etc/nginx/sites-available/cvbiolabs
sed -i 's/yourdomain.com/cvbiolabs.com/g' /etc/nginx/sites-available/cvbiolabs
ln -s /etc/nginx/sites-available/cvbiolabs /etc/nginx/sites-enabled/
rm /etc/nginx/sites-enabled/default
nginx -t && systemctl restart nginx

# Configure Supervisor
cp deployment/supervisor.conf /etc/supervisor/conf.d/cvbiolabs.conf
supervisorctl reread && supervisorctl update
supervisorctl start cvbiolabs

# Setup firewall
ufw allow ssh
ufw allow 'Nginx Full'
ufw --force enable
```

### Step 6: SSL Certificate (2 minutes)
```bash
# Install Certbot
apt install -y certbot python3-certbot-nginx

# Get certificate
certbot --nginx -d cvbiolabs.com -d www.cvbiolabs.com
```

## ✅ Verification

Test your deployment:
```bash
# Check services
systemctl status nginx
systemctl status mysql
supervisorctl status cvbiolabs

# Test application
curl -I https://www.cvbiolabs.com
curl https://www.cvbiolabs.com/health
```

## 🔧 Essential Configuration

### Environment Variables (.env)
```bash
# Required variables to update:
SECRET_KEY=generate-32-char-secret
DB_PASSWORD=your-database-password
MAIL_USERNAME=info@cvbiolabs.com
MAIL_PASSWORD=your-email-password
ADMIN_USERNAME=admin@cvbiolabs.com
ADMIN_PASSWORD=secure-admin-password
RAZORPAY_KEY_ID=your-razorpay-key
RAZORPAY_KEY_SECRET=your-razorpay-secret
```

### DNS Configuration
Point your domain to the droplet IP:
```
A    @              YOUR_DROPLET_IP
A    www            YOUR_DROPLET_IP
```

## 🚨 Security Essentials

```bash
# Disable root SSH login
sed -i 's/PermitRootLogin yes/PermitRootLogin no/' /etc/ssh/sshd_config
systemctl restart ssh

# Install fail2ban
apt install -y fail2ban
systemctl enable fail2ban

# Setup automatic backups
chmod +x deployment/backup-restore.sh
cp deployment/backup-restore.sh /root/
echo "0 2 * * * /root/backup-restore.sh backup" | crontab -
```

## 📊 Monitoring

```bash
# Check logs
tail -f /var/www/cvbiolabs/logs/app.log
tail -f /var/log/nginx/access.log

# Monitor resources
htop
df -h
free -h

# Check application status
supervisorctl status
```

## 🔄 Updates

```bash
# Update application
cd /var/www/cvbiolabs
git pull origin main
source venv/bin/activate
pip install -r requirements.txt
supervisorctl restart cvbiolabs
```

## 💰 Cost Breakdown

**Minimum Setup:**
- Droplet (2GB): $12/month
- Domain: $10-15/year
- **Total**: ~$13/month

**Recommended Setup:**
- Droplet (4GB): $24/month  
- Managed Database: $15/month
- Domain: $10-15/year
- **Total**: ~$40/month

## 🆘 Quick Troubleshooting

**Application not starting:**
```bash
supervisorctl tail cvbiolabs stderr
```

**Database connection error:**
```bash
mysql -u cvbiolabs_user -p cvbiolabs
```

**Nginx error:**
```bash
nginx -t
tail -f /var/log/nginx/error.log
```

**SSL issues:**
```bash
certbot certificates
certbot renew --dry-run
```

## 📞 Need Help?

1. Check the full deployment guide: `deployment/digitalocean-deployment-guide.md`
2. Review the troubleshooting checklist: `deployment/deployment-checklist.md`
3. Check application logs for specific errors
4. Verify all environment variables are set correctly

---

**🎉 Congratulations!** Your CVBioLabs application should now be running at `https://www.cvbiolabs.com`