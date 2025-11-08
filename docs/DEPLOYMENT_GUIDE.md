# YaQuoiCeSoir - Production Deployment Guide

## Overview

This guide covers deploying YaQuoiCeSoir to a production Linux server with Apache/Nginx and MySQL.

## Quick Start

```bash
# 1. Clone or pull the repository
git clone git@gitlab.com:SuperT0f/yaquoicesoir.git
cd yaquoicesoir

# 2. Use the interactive menu for deployment
make menu
# Select "Export & Deploy" → "Deploy to Production"

# OR use make directly
make deploy
```

## Manual Deployment Steps

### 1. Backend Setup

```bash
cd backend

# Install dependencies
composer install --no-dev --optimize-autoloader

# Create .env from template
cp .env.example .env

# Generate app key
php artisan key:generate

# Configure database (edit .env)
# - DB_HOST=localhost (NOT 127.0.0.1 for socket connection)
# - DB_DATABASE=yaquoicesoir
# - DB_USERNAME=yaquoicesoir
# - DB_PASSWORD=<your_password>

# Run migrations
php artisan migrate --force

# Import TV data
php artisan tv:update
```

### 2. Apache Configuration

Create a virtual host pointing to `backend/public/`:

```apache
<VirtualHost *:443>
    ServerName yaquoicesoir.prigent.site
    
    DocumentRoot /srv/vhosts/yaquoicesoir/backend/public
    
    <Directory /srv/vhosts/yaquoicesoir/backend/public>
        AllowOverride All
        Require all granted
    </Directory>
    
    # Enable SSL
    SSLEngine on
    SSLCertificateFile /path/to/cert.pem
    SSLCertificateKeyFile /path/to/key.pem
</VirtualHost>
```

### 3. Database Setup

```bash
# Create database
mysql -u root -p
CREATE DATABASE yaquoicesoir CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'yaquoicesoir'@'localhost' IDENTIFIED BY 'password';
GRANT ALL PRIVILEGES ON yaquoicesoir.* TO 'yaquoicesoir'@'localhost';
FLUSH PRIVILEGES;
exit;
```

### 4. Production Optimization

```bash
cd backend

# Cache configuration
php artisan config:cache

# Cache routes
php artisan route:cache

# Cache views
php artisan view:cache
```

### 5. Setup Backoffice

The backoffice is accessed at: `/api/backoffice` or `/backoffice`

**Configuration:**
- Set `BACKOFFICE_PASSWORD` in `.env`
- Default: `admin` (not recommended for production!)

```bash
# Edit .env
BACKOFFICE_PASSWORD=YourSecurePassword123!
```

## Troubleshooting

### Database Connection Refused

**Problem**: `SQLSTATE[HY000] [2002] Connection refused`

**Solution**: Use `localhost` instead of `127.0.0.1` in `.env`

```env
DB_HOST=localhost    # ✅ Correct (uses socket)
DB_HOST=127.0.0.1    # ❌ Wrong (uses TCP, fails if MySQL is local)
```

### Backoffice Returns 404

**Problem**: `/api/backoffice` returns 404

**Check:**
1. Verify `.htaccess` file is in place: `backend/.htaccess`
2. Check Apache has `mod_rewrite` enabled: `a2enmod rewrite`
3. Restart Apache: `systemctl restart apache2`
4. Check logs: `tail -50 backend/storage/logs/laravel.log`

**Solution**: Ensure vhost DocumentRoot points to `backend/public/`

### Permission Denied

**Problem**: Cannot write to `storage/` or `bootstrap/cache/`

**Solution**:
```bash
cd backend
chown -R www-data:www-data storage/
chown -R www-data:www-data bootstrap/cache/
chmod -R 775 storage/
chmod -R 775 bootstrap/cache/
```

### Corrupted .env File

**Problem**: `Failed to parse dotenv file. Encountered unexpected whitespace...`

**Solution**: Rebuild `.env` from template

```bash
cd backend

# Backup corrupt .env
cp .env .env.corrupt

# Recreate from example
cp .env.example .env

# Reconfigure values
nano .env

# Test Laravel
php artisan tinker
exit
```

## Monitoring

### Check Application Status

```bash
cd backend

# Database connection
php artisan db:show

# Cache status
php artisan cache:show

# Log files
tail -100 storage/logs/laravel.log
```

### Monitor Services

```bash
# MySQL
mysql -u root -p -e "SELECT VERSION();"

# PHP-FPM (if used)
systemctl status php-fpm

# Apache
systemctl status apache2
```

## Updates

### Update TV Data

```bash
cd backend

# Manual update
php artisan tv:update

# Via backoffice UI
# Navigate to /api/backoffice → "Update TV Data"

# Via cron (recommended for production)
# Add to crontab:
# 0 3 * * * cd /srv/vhosts/yaquoicesoir/backend && php artisan tv:update
```

### Pull Latest Code

```bash
cd /srv/vhosts/yaquoicesoir

# Note: Production server may not have git
# Use FTP/SCP or continuous deployment pipeline instead

# If git is available:
git pull origin main
cd backend
composer install --no-dev
php artisan migrate --force
php artisan config:cache
```

## Backup & Recovery

### Backup Database

```bash
# Daily backup
mysqldump -u yaquoicesoir -p yaquoicesoir > backup-$(date +%Y%m%d).sql

# With compression
mysqldump -u yaquoicesoir -p yaquoicesoir | gzip > backup-$(date +%Y%m%d).sql.gz
```

### Restore Database

```bash
mysql -u yaquoicesoir -p yaquoicesoir < backup-20250101.sql
```

### Backup Images

```bash
tar czf images-backup-$(date +%Y%m%d).tar.gz backend/storage/app/public/images/
```

## Performance Optimization

### Enable Caching

```env
# .env
CACHE_DRIVER=redis    # or 'database'
SESSION_DRIVER=redis  # or 'database'
```

### Enable Queuing

For background image downloads:

```env
QUEUE_CONNECTION=database
```

## Security

### Essential Security Steps

1. **Change default passwords**
   ```env
   BACKOFFICE_PASSWORD=ComplexPassword123!@#
   ```

2. **Disable debug mode**
   ```env
   APP_DEBUG=false
   ```

3. **Enable HTTPS**
   - Use Let's Encrypt for free certificates
   - Force redirect from HTTP to HTTPS

4. **Restrict backoffice access**
   - Add IP whitelist (if possible)
   - Use VPN or private network

5. **Set proper file permissions**
   ```bash
   chmod 644 backend/public/index.php
   chmod 750 backend/storage/
   chmod 750 backend/bootstrap/cache/
   ```

6. **Keep Laravel updated**
   ```bash
   composer update --no-dev
   ```

## SSL/TLS Certificates

### Using Let's Encrypt (Recommended)

```bash
# Install certbot
sudo apt-get install certbot python3-certbot-apache

# Get certificate
sudo certbot certonly --apache -d yaquoicesoir.prigent.site

# Auto-renew (automatic with certbot)
sudo systemctl enable certbot.timer
```

## Support & Debugging

### Enable Debug Mode (Temporarily)

```env
# .env - ONLY for troubleshooting!
APP_DEBUG=true
APP_LOG_LEVEL=debug
```

**Warning**: Disable after fixing the issue!

### Check Status

```bash
cd backend

# List routes
php artisan route:list

# Check migrations
php artisan migrate:status

# Test database
php artisan tinker
>>> DB::connection()->getPdo();
>>> exit
```

### View Error Logs

```bash
# Recent 50 lines
tail -50 backend/storage/logs/laravel.log

# Follow in real-time
tail -f backend/storage/logs/laravel.log

# Search for errors
grep ERROR backend/storage/logs/laravel.log
```

---

**Last Updated**: November 2024

For more information, see:
- [PRODUCTION_SETUP.md](./PRODUCTION_SETUP.md) - Initial setup
- [PRODUCTION_DEPLOYMENT.md](./PRODUCTION_DEPLOYMENT.md) - Deployment details
- [Backend README](../backend/README.md) - Backend documentation
