# Production Setup Guide

## Overview

This guide explains how to sync your local Laravel database to production MySQL.

## Prerequisites

- Local Laravel backend with populated database
- SSH access to production server
- Production MySQL database credentials

## Step 1: Configure Production Database

### 1.1 Get Production Database Credentials

You need the following information from your production server:
- Database host (usually `localhost` or `127.0.0.1`)
- Database name
- Database username
- Database password
- Database port (default: 3306)

### 1.2 Update `.env.production`

Edit `backend/.env.production` with your production credentials:

```bash
cd backend
nano .env.production
```

Update these lines:
```env
DB_HOST=127.0.0.1           # Your production MySQL host
DB_PORT=3306                # Your production MySQL port
DB_DATABASE=yaquoicesoir_prod  # Your production database name
DB_USERNAME=yaquoicesoir_prod  # Your production database user
DB_PASSWORD=YOUR_PROD_PASSWORD # Your production database password
```

**Important**: Keep `.env.production` secure and never commit it to git!

## Step 2: Test Connection

Test the connection to your production database:

```bash
cd backend
php artisan sync:production --test
```

Expected output:
```
🔄 Production Database Sync

📋 Production Database Config:
  Host: 127.0.0.1
  Database: yaquoicesoir_prod
  Username: yaquoicesoir_prod

🔌 Testing production database connection...
✅ Connected to production database
✅ Production database connection successful!
```

If the connection fails, check:
- Database credentials are correct
- MySQL server is accessible from your location
- Firewall rules allow connection
- MySQL user has appropriate permissions

## Step 3: Setup Production Database Schema

You need to create the tables in production. You have two options:

### Option A: SSH to Production and Run Migrations

```bash
ssh your-user@your-production-server
cd /path/to/your/laravel/app
php artisan migrate --force
```

### Option B: Export and Import Schema

From your local machine:

```bash
# Export schema only (no data)
cd backend
mysqldump -u yaquoicesoir -p --no-data yaquoicesoir > schema.sql

# Copy to production
scp schema.sql your-user@your-server:/tmp/

# SSH to production and import
ssh your-user@your-server
mysql -u your_prod_user -p your_prod_database < /tmp/schema.sql
```

## Step 4: Sync Data to Production

### Full Sync (Channels + Programmes)

```bash
cd backend
php artisan sync:production
```

You'll be asked to confirm:
```
⚠️  This will sync data to PRODUCTION. Continue? (yes/no)
```

Type `yes` and press Enter.

### Sync Only Channels

```bash
php artisan sync:production --channels-only
```

### Sync Only Programmes

```bash
php artisan sync:production --programmes-only
```

## Step 5: Verify Production Data

After syncing, verify the data in production:

```bash
# SSH to production
ssh your-user@your-server

# Check data
mysql -u your_user -p your_database -e "
SELECT 'Channels' as table_name, COUNT(*) as count FROM channels
UNION ALL
SELECT 'Programmes', COUNT(*) FROM programmes;
"
```

## Automated Workflow

### Using Make Commands

Add to your workflow:

```bash
# Update local data
make tv-import

# Sync to production
make sync-production
```

### Setup Cron Job

To automatically update production daily:

```bash
# On production server
crontab -e

# Add this line (runs at 3 AM daily)
0 3 * * * cd /path/to/laravel && php artisan tv:update > /dev/null 2>&1
```

Or sync from local to production:

```bash
# On local machine
crontab -e

# Import and sync (runs at 2 AM daily)
0 2 * * * cd /path/to/project/backend && php artisan xmltv:import --download && php artisan sync:production --no-interaction
```

## Security Best Practices

### 1. Use SSH Tunnel for Database Connection

If production MySQL doesn't allow remote connections:

```bash
# Create SSH tunnel (run in separate terminal)
ssh -L 3307:localhost:3306 your-user@your-server

# Update .env.production
DB_HOST=127.0.0.1
DB_PORT=3307
```

Then run sync command in another terminal.

### 2. Use Environment Variables

Instead of storing credentials in `.env.production`, use environment variables:

```bash
# Export variables
export PROD_DB_HOST=your-host
export PROD_DB_NAME=your-database
export PROD_DB_USER=your-user
export PROD_DB_PASS=your-password

# Update .env.production to use them
DB_HOST=${PROD_DB_HOST}
DB_DATABASE=${PROD_DB_NAME}
DB_USERNAME=${PROD_DB_USER}
DB_PASSWORD=${PROD_DB_PASS}
```

### 3. Restrict Database User Permissions

Create a dedicated MySQL user with minimal permissions:

```sql
CREATE USER 'yaquoicesoir_sync'@'your-ip' IDENTIFIED BY 'secure-password';
GRANT SELECT, INSERT, UPDATE, DELETE ON yaquoicesoir_prod.* TO 'yaquoicesoir_sync'@'your-ip';
FLUSH PRIVILEGES;
```

### 4. Use VPN

For added security, connect through a VPN before syncing to production.

## Troubleshooting

### Connection Timeout

```bash
# Increase timeout in .env.production
DB_TIMEOUT=60
```

### Permission Denied

Check MySQL user permissions:
```sql
SHOW GRANTS FOR 'your_user'@'your_host';
```

### Large Dataset Issues

For large datasets, increase PHP limits:

```bash
php -d memory_limit=512M -d max_execution_time=300 artisan sync:production
```

### Network Issues

Use compression for faster sync:

```bash
# Enable compression in MySQL connection
# Add to config/database.php production connection:
'options' => [
    PDO::MYSQL_ATTR_COMPRESS => true,
],
```

## Command Reference

| Command | Description |
|---------|-------------|
| `php artisan sync:production --test` | Test connection without syncing |
| `php artisan sync:production` | Full sync (channels + programmes) |
| `php artisan sync:production --channels-only` | Sync only channels |
| `php artisan sync:production --programmes-only` | Sync only programmes |

## Complete Workflow Example

```bash
# 1. Update local data
cd backend
php artisan tv:update

# 2. Verify local data
mysql -u yaquoicesoir -p yaquoicesoir -e "
SELECT COUNT(*) as programmes FROM programmes;
SELECT COUNT(*) as channels FROM channels WHERE id IN (
    SELECT DISTINCT channel_id FROM programmes
);
"

# 3. Test production connection
php artisan sync:production --test

# 4. Sync to production
php artisan sync:production

# 5. Verify production data
# (SSH to production and check)
```

## Rollback Strategy

If sync fails or data is incorrect:

### 1. Backup Production Before Sync

```bash
# On production server
mysqldump -u user -p database > backup_$(date +%Y%m%d_%H%M%S).sql
```

### 2. Restore from Backup

```bash
mysql -u user -p database < backup_20241101_020000.sql
```

## Support

For issues:
1. Check logs: `backend/storage/logs/laravel.log`
2. Run with verbose mode: `php artisan sync:production -vvv`
3. Test connection: `php artisan sync:production --test`

## Next Steps

After successful setup:
1. ✅ Test API endpoints on production
2. ✅ Setup automated daily updates
3. ✅ Monitor sync logs
4. ✅ Create backup strategy
5. ✅ Document production URLs for frontend
