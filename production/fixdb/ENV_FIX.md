# 🔧 .env File Fix Guide

## Problem
```
The environment file is invalid!
Failed to parse dotenv file. Encountered unexpected whitespace at ["${PUSHER_PORT}"te].
```

## Cause
Corrupted PUSHER_PORT line in `.env`:
```
PUSHER_PORT="${PUSHER_PORT}"te  ← WRONG
```

Should be:
```
PUSHER_PORT=443  ← CORRECT
```

## Quick Fix

Run this script in production:
```bash
bash /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/production/fixdb/fix-env-pusher.sh
```

**It will:**
- Backup current `.env`
- Fix PUSHER_PORT
- Test Laravel
- Clear caches

## Manual Fix

If script doesn't work:

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# 1. Backup
cp .env .env.backup

# 2. Edit
nano .env

# 3. Find this line:
PUSHER_PORT="${PUSHER_PORT}"te

# 4. Replace with:
PUSHER_PORT=443

# 5. Save (Ctrl+X, Y, Enter)

# 6. Test
php artisan --version

# 7. Clear caches
php artisan cache:clear
php artisan config:cache
```

## Valid .env (Production)

Minimal valid `.env`:

```env
APP_NAME=YaQuoiCeSoir
APP_ENV=production
APP_KEY=base64:YOUR_KEY_HERE
APP_DEBUG=false
APP_URL=https://yaquoicesoir.prigent.site

DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=yaquoicesoir
DB_USERNAME=yaquoicesoir
DB_PASSWORD=REDACTED_TVDB_PASSWORD

LOG_CHANNEL=stack
LOG_LEVEL=error

CACHE_DRIVER=file
SESSION_DRIVER=file

PUSHER_PORT=443
```

## After Fixing

```bash
# 1. Verify .env is valid
php -l .env  # Should show no errors

# 2. Test Laravel
php artisan --version

# 3. Clear all caches
php artisan cache:clear
php artisan config:clear
php artisan view:clear

# 4. Recache
php artisan config:cache
php artisan route:cache

# 5. Restart PHP-FPM
sudo systemctl restart php-fpm

# 6. Test
https://yaquoicesoir.prigent.site/backoffice
```

## If Still Broken

Check `.env` syntax:
```bash
cat .env | grep -E '^[A-Z_]+=' | head -20
```

Each line should be:
```
KEY=value
```

NOT:
```
KEY="${SOMETHING}"invalid
```

## Emergency Restore

```bash
# Find backup
ls -la .env.backup.*

# Restore
cp .env.backup.XXXXXX .env

# Verify
php artisan --version
```

## Common Issues

| Error | Fix |
|-------|-----|
| `Encountered unexpected whitespace` | Remove spaces/quotes around value |
| `Failed to parse dotenv file` | Check each line format |
| `Invalid APP_KEY` | Must be `base64:...` |
| `DB connection refused` | Check DB credentials |

## Checklist

- [ ] PUSHER_PORT=443 (not "${...}")
- [ ] No quotes around values (unless string)
- [ ] Each line: KEY=value
- [ ] APP_KEY starts with "base64:"
- [ ] DB_PASSWORD correct
- [ ] php artisan --version works
- [ ] Caches cleared
- [ ] PHP-FPM restarted

Done! ✅
