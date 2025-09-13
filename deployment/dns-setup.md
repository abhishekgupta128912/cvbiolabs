# DNS Setup Guide for www.cvbiolabs.com

## DNS Records Configuration

To point your domain `www.cvbiolabs.com` to your DigitalOcean droplet, you need to configure the following DNS records:

### Required DNS Records

| Type | Name | Value | TTL |
|------|------|-------|-----|
| A | @ | YOUR_DROPLET_IP | 3600 |
| A | www | YOUR_DROPLET_IP | 3600 |
| CNAME | www | cvbiolabs.com | 3600 |

### Step-by-Step DNS Configuration

#### Option 1: Using DigitalOcean DNS (Recommended)

1. **Add Domain to DigitalOcean:**
   - Go to DigitalOcean Control Panel
   - Navigate to "Networking" → "Domains"
   - Click "Add Domain"
   - Enter `cvbiolabs.com`
   - Select your droplet

2. **Configure DNS Records:**
   ```
   A     @     YOUR_DROPLET_IP
   A     www   YOUR_DROPLET_IP
   ```

3. **Update Nameservers at Domain Registrar:**
   - Point your domain to DigitalOcean nameservers:
   ```
   ns1.digitalocean.com
   ns2.digitalocean.com
   ns3.digitalocean.com
   ```

#### Option 2: Using Your Domain Registrar's DNS

If you prefer to use your domain registrar's DNS management:

1. **Login to your domain registrar** (GoDaddy, Namecheap, etc.)

2. **Add/Update DNS Records:**
   ```
   Type: A
   Name: @
   Value: YOUR_DROPLET_IP
   TTL: 3600

   Type: A  
   Name: www
   Value: YOUR_DROPLET_IP
   TTL: 3600
   ```

### Verification

After configuring DNS records, verify they're working:

```bash
# Check A record for root domain
dig cvbiolabs.com

# Check A record for www subdomain
dig www.cvbiolabs.com

# Check from different locations
nslookup cvbiolabs.com 8.8.8.8
nslookup www.cvbiolabs.com 8.8.8.8
```

### DNS Propagation

- **Propagation Time**: 24-48 hours (usually much faster)
- **Check Propagation**: Use tools like:
  - https://www.whatsmydns.net/
  - https://dnschecker.org/

### SSL Certificate Considerations

Once DNS is properly configured and propagating:

1. **Wait for DNS propagation** (at least 15-30 minutes)
2. **Run SSL certificate setup:**
   ```bash
   certbot --nginx -d cvbiolabs.com -d www.cvbiolabs.com
   ```

### Common DNS Configurations

#### Redirect www to non-www (or vice versa)

If you want to redirect `www.cvbiolabs.com` to `cvbiolabs.com`:

**Nginx Configuration:**
```nginx
server {
    listen 80;
    listen 443 ssl http2;
    server_name www.cvbiolabs.com;
    
    ssl_certificate /etc/letsencrypt/live/cvbiolabs.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/cvbiolabs.com/privkey.pem;
    
    return 301 https://cvbiolabs.com$request_uri;
}
```

#### Email DNS Records (Optional)

If you plan to use email with your domain:

```
Type: MX
Name: @
Value: mail.cvbiolabs.com
Priority: 10

Type: A
Name: mail
Value: YOUR_DROPLET_IP
```

### Troubleshooting DNS Issues

#### DNS Not Resolving
```bash
# Check if DNS servers are responding
nslookup cvbiolabs.com

# Check specific DNS server
nslookup cvbiolabs.com 8.8.8.8

# Flush local DNS cache (if testing locally)
# On Ubuntu/Linux:
sudo systemctl flush-dns
# On macOS:
sudo dscacheutil -flushcache
# On Windows:
ipconfig /flushdns
```

#### SSL Certificate Issues
```bash
# Check if domain resolves to correct IP
ping cvbiolabs.com
ping www.cvbiolabs.com

# Test HTTP access first
curl -I http://cvbiolabs.com
curl -I http://www.cvbiolabs.com

# Then try HTTPS
curl -I https://cvbiolabs.com
curl -I https://www.cvbiolabs.com
```

### DNS Security (Optional)

For enhanced security, consider:

1. **CAA Records** (Certificate Authority Authorization):
   ```
   Type: CAA
   Name: @
   Value: 0 issue "letsencrypt.org"
   ```

2. **DNSSEC** (if supported by your registrar)

### Monitoring DNS

Set up monitoring to alert you if DNS resolution fails:

```bash
# Simple monitoring script
#!/bin/bash
if ! nslookup cvbiolabs.com > /dev/null 2>&1; then
    echo "DNS resolution failed for cvbiolabs.com" | mail -s "DNS Alert" admin@cvbiolabs.com
fi
```

### DNS Checklist

- [ ] A record for root domain (@) pointing to droplet IP
- [ ] A record for www subdomain pointing to droplet IP  
- [ ] Nameservers updated at domain registrar
- [ ] DNS propagation verified
- [ ] HTTP access working
- [ ] SSL certificate obtained and working
- [ ] HTTPS redirect configured
- [ ] Email DNS records configured (if needed)

### Support

If you encounter DNS issues:

1. **Check DigitalOcean Community**: https://www.digitalocean.com/community/
2. **Contact your domain registrar** for nameserver issues
3. **Use online DNS tools** for troubleshooting
4. **Wait for full propagation** (up to 48 hours)

---

**Note**: Replace `YOUR_DROPLET_IP` with your actual DigitalOcean droplet IP address throughout this guide.