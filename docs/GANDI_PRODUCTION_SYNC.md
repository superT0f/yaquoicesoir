# Gandi PaaS Production Sync Guide

## Overview

Quick guide to sync your local Laravel database to Gandi PaaS production MySQL.

## Your Gandi Setup

- **Host**: `sftp.dc2.gpaas.net`
- **Login**: `REDACTED_G_LOGIN`
- **Production Path**: `/vhosts/yaquoicesoir.prigent.site/htdocs/`

## Quick Start (2 Terminals Method)

### Terminal 1: Create SSH Tunnel

```bash
make tunnel-mysql
```

This creates an SSH tunnel from your local port 13306 to production MySQL port 3306.
**Keep this terminal open!**

### Terminal 2: Configure and Sync

1. **First time setup** - Configure production credentials:
   ```bash
   cd backend
   nano .env.production
   ```
   
   Update:
   ```env
   DB_HOST=127.0.0.1
   DB_PORT=13306
   DB_DATABASE=yaquoicesoir
   DB_USERNAME=yaquoicesoir
   DB_PASSWORD=YOUR_PRODUCTION_MYSQL_PASSWORD
   ```

2. **Test connection**:
   ```bash
   php artisan sync:production --test
   ```

3. **Sync data**:
   ```bash
   php artisan sync:production
   ```

## Alternative: Manual SSH Tunnel

If `make tunnel-mysql` doesn't work:

```bash
ssh -L 13306:localhost:3306 $G_LOGIN@$G_HOST
```

Then in another terminal, run the sync commands.

## One-Time Setup: Production Database Schema

Before first sync, ensure production has the correct database schema.

### Option 1: Export and Upload Schema

```bash
# Export schema from local
cd backend
mysqldump -u yaquoicesoir -p --no-data yaquoicesoir > schema.sql

# Copy to production (using existing mount)
make mount
cp backend/schema.sql production/
make umount

# SSH to production and import
ssh $G_LOGIN@$G_HOST
cd /vhosts/yaquoicesoir.prigent.site/htdocs
mysql -u yaquoicesoir -p yaquoicesoir < schema.sql
```

### Option 2: Run Migrations on Production

```bash
# SSH to production
ssh $G_LOGIN@$G_HOST
cd /vhosts/yaquoicesoir.prigent.site/htdocs

# Run migrations
php artisan migrate --force
```

## Complete Workflow

```bash
# 1. Update local data
make tv-import

# 2. Open tunnel (Terminal 1)
make tunnel-mysql

# 3. In Terminal 2, test connection
cd backend
php artisan sync:production --test

# 4. Sync to production
php artisan sync:production

# 5. Verify on production
ssh $G_LOGIN@$G_HOST
mysql -u yaquoicesoir -p yaquoicesoir -e "
SELECT 'Channels' as t, COUNT(*) as c FROM channels
UNION ALL
SELECT 'Programmes', COUNT(*) FROM programmes;
"
```

## Makefile Commands

| Command | Description |
|---------|-------------|
| `make tunnel-mysql` | Create SSH tunnel for MySQL |
| `make sync-production-test` | Test production connection |
| `make sync-production` | Sync all data to production |
| `make mount` | Mount production filesystem |
| `make umount` | Unmount production filesystem |

## Troubleshooting

### "Connection refused"

Check that:
1. SSH tunnel is running (`make tunnel-mysql`)
2. `.env.production` has correct port (13306)
3. MySQL password is correct

### "Access denied"

Check:
1. MySQL username in `.env.production`
2. MySQL password in `.env.production`
3. User has permissions on production database

### "SSH tunnel fails"

Try manual SSH:
```bash
ssh $G_LOGIN@$G_HOST
```

If this works, the tunnel should work too.

## Security Notes

✓ `.env.production` is in `.gitignore` - never commit it!
✓ SSH tunnel encrypts all data in transit
✓ Use strong MySQL passwords
✓ Close tunnel when not in use

## Environment Variables

Your Gandi credentials are already set:
```bash
echo $G_HOST    # sftp.dc2.gpaas.net
echo $G_LOGIN   # REDACTED_G_LOGIN
```

If not set, add to `~/.bashrc`:
```bash
export G_HOST=sftp.dc2.gpaas.net
export G_LOGIN=REDACTED_G_LOGIN
export G_PASSWD=your_ssh_password
```

## Daily Workflow

```bash
# Morning: Update and sync
make tv-import                    # Get latest TV data
make tunnel-mysql &              # Open tunnel in background
sleep 5                          # Wait for tunnel
make sync-production             # Sync to production
```

## Automation

Setup cron for automatic daily updates:

```bash
crontab -e

# Add:
0 2 * * * cd /path/to/project && source ~/.bashrc && make tv-import && make tunnel-mysql & sleep 5 && make sync-production
```

## Quick Reference

```bash
# Setup
./setup-production.sh

# Daily use
make tunnel-mysql               # Terminal 1
make sync-production           # Terminal 2

# Verify
ssh $G_LOGIN@$G_HOST
mysql -u yaquoicesoir -p
> USE yaquoicesoir;
> SELECT COUNT(*) FROM programmes;
```
