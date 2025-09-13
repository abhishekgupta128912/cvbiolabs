# CVBioLabs DigitalOcean Deployment Checklist

## Pre-Deployment Preparation

### 1. Domain and DNS Setup
- [ ] Purchase domain name
- [ ] Configure DNS A records to point to DigitalOcean droplet IP
- [ ] Set up www subdomain (CNAME or A record)
- [ ] Verify DNS propagation

### 2. DigitalOcean Account Setup
- [ ] Create DigitalOcean account
- [ ] Add payment method
- [ ] Generate SSH key pair
- [ ] Upload SSH public key to DigitalOcean

### 3. Environment Configuration
- [ ] Copy `.env.production` template
- [ ] Generate secure SECRET_KEY (32+ characters)
- [ ] Configure database credentials
- [ ] Set up email SMTP settings
- [ ] Configure Razorpay production keys
- [ ] Set up reCAPTCHA production keys
- [ ] Configure Redis connection (if using managed Redis)

### 4. Code Preparation
- [ ] Test application locally
- [ ] Commit all changes to Git
- [ ] Push to GitHub/GitLab repository
- [ ] Tag release version

## Deployment Steps

### 1. Create DigitalOcean Resources

#### Option A: Single Droplet
- [ ] Create Ubuntu 22.04 droplet (minimum 2GB RAM)
- [ ] Enable monitoring and backups
- [ ] Note droplet IP address

#### Option B: App Platform + Managed Database
- [ ] Create managed MySQL database
- [ ] Create managed Redis (optional)
- [ ] Set up App Platform application
- [ ] Configure environment variables

### 2. Server Setup (Single Droplet Only)
- [ ] Connect to droplet via SSH
- [ ] Update system packages
- [ ] Install required software (Python, Nginx, MySQL, Redis, etc.)
- [ ] Configure firewall (UFW)
- [ ] Set up fail2ban (optional but recommended)

### 3. Database Setup
- [ ] Create MySQL database `cvbiolabs`
- [ ] Create database user with appropriate permissions
- [ ] Import database schema from `database.sql`
- [ ] Run `init_production_db.py` to set up admin user
- [ ] Test database connection

### 4. Application Deployment
- [ ] Clone repository to `/var/www/cvbiolabs`
- [ ] Create Python virtual environment
- [ ] Install dependencies from `requirements.txt`
- [ ] Set up environment configuration
- [ ] Create necessary directories (logs, uploads, etc.)
- [ ] Set proper file permissions

### 5. Web Server Configuration
- [ ] Configure Nginx with provided config
- [ ] Update domain names in Nginx config
- [ ] Test Nginx configuration
- [ ] Enable Nginx site
- [ ] Restart Nginx service

### 6. Process Management
- [ ] Configure Supervisor for Gunicorn
- [ ] Start application with Supervisor
- [ ] Verify application is running
- [ ] Test application accessibility

### 7. SSL Certificate
- [ ] Install Certbot
- [ ] Obtain Let's Encrypt SSL certificate
- [ ] Configure automatic renewal
- [ ] Test HTTPS access
- [ ] Verify SSL rating (A+ recommended)

### 8. Security Configuration
- [ ] Configure firewall rules
- [ ] Set up fail2ban for SSH protection
- [ ] Disable root SSH login
- [ ] Configure automatic security updates
- [ ] Set up log monitoring

## Post-Deployment Verification

### 1. Functionality Testing
- [ ] Test user registration and login
- [ ] Test email functionality (OTP, notifications)
- [ ] Test file uploads
- [ ] Test payment integration
- [ ] Test admin panel access
- [ ] Test doctor and staff portals

### 2. Performance Testing
- [ ] Check page load times
- [ ] Test under load (optional)
- [ ] Monitor memory and CPU usage
- [ ] Check database performance

### 3. Security Testing
- [ ] Verify HTTPS is working
- [ ] Test security headers
- [ ] Check for exposed sensitive information
- [ ] Verify CSRF protection
- [ ] Test rate limiting

### 4. Monitoring Setup
- [ ] Configure log rotation
- [ ] Set up database backups
- [ ] Configure monitoring alerts
- [ ] Test backup and restore procedures
- [ ] Set up uptime monitoring

## Maintenance Tasks

### Daily
- [ ] Check application logs for errors
- [ ] Monitor system resources
- [ ] Verify backup completion

### Weekly
- [ ] Review security logs
- [ ] Check SSL certificate expiry
- [ ] Update system packages
- [ ] Review performance metrics

### Monthly
- [ ] Test backup restore procedure
- [ ] Review and rotate logs
- [ ] Update application dependencies
- [ ] Security audit

## Troubleshooting Common Issues

### Application Won't Start
1. Check Supervisor logs: `supervisorctl tail cvbiolabs`
2. Check Gunicorn logs: `tail -f /var/www/cvbiolabs/logs/gunicorn_error.log`
3. Verify environment variables
4. Check database connectivity
5. Verify file permissions

### Database Connection Issues
1. Check MySQL service status: `systemctl status mysql`
2. Verify database credentials
3. Check firewall rules
4. Test connection manually: `mysql -u username -p`

### SSL Certificate Issues
1. Check certificate expiry: `certbot certificates`
2. Renew certificate: `certbot renew`
3. Check Nginx configuration
4. Verify DNS records

### Performance Issues
1. Check system resources: `htop`, `free -h`, `df -h`
2. Monitor database queries
3. Check Nginx access logs
4. Review Gunicorn worker configuration

## Emergency Procedures

### Application Rollback
1. Stop application: `supervisorctl stop cvbiolabs`
2. Restore from backup: `./backup-restore.sh restore backup_file.tar.gz`
3. Start application: `supervisorctl start cvbiolabs`

### Database Recovery
1. Stop application
2. Restore database: `mysql -u user -p database < backup.sql`
3. Start application
4. Verify functionality

### Server Recovery
1. Boot from backup/snapshot
2. Update DNS if IP changed
3. Verify all services
4. Test application functionality

## Contact Information

### Support Contacts
- **Technical Lead**: [email]
- **DevOps**: [email]
- **Emergency**: [phone]

### Service Providers
- **Domain Registrar**: [details]
- **DigitalOcean**: [account details]
- **Email Provider**: [details]
- **Payment Gateway**: [Razorpay support]

## Documentation Links
- [DigitalOcean Documentation](https://docs.digitalocean.com/)
- [Flask Documentation](https://flask.palletsprojects.com/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [Let's Encrypt Documentation](https://letsencrypt.org/docs/)

---

**Note**: This checklist should be customized based on your specific requirements and kept updated as your deployment process evolves.