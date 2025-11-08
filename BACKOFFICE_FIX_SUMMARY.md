# Backoffice 404 Fix - Complete Summary

## Issues Resolved

### 1. ❌ Backoffice Routes Returning 404
**Problem:** Routes were configured in `web.php` but served under `/api/` prefix in production, causing 404 errors.

**Solution:**
- Moved backoffice routes from `routes/web.php` to `routes/api.php`
- Now accessible via `/api/backoffice/` (correct URL)
- Previously tried to access via `/backoffice` (incorrect)

### 2. ❌ Middleware Not Handling API Requests
**Problem:** `BackofficeAuth` middleware was designed for web redirects, breaking API requests.

**Solution:**
- Updated middleware to check if request wants JSON or is an API request
- Returns `401` JSON response for API requests instead of redirecting
- Maintains backward compatibility with web requests

### 3. ❌ Incomplete File Deployment
**Problem:** Makefile wasn't deploying all necessary files (middleware, routes, bootstrap).

**Solution:**
- Added `api.php` routes deployment
- Added `BackofficeAuth` middleware deployment
- Added `bootstrap/app.php` deployment (contains middleware aliases)
- Added login view deployment

## Files Modified

### `/backend/routes/api.php`
- ✅ Added backoffice route group with prefix
- ✅ All routes now under `/api/backoffice/`
- ✅ Public routes: login, authenticate
- ✅ Protected routes: dashboard, command, images, logout

### `/backend/routes/web.php`
- ✅ Removed backoffice routes (moved to api.php)
- ✅ Kept minimal web structure for Laravel

### `/backend/app/Http/Middleware/BackofficeAuth.php`
- ✅ Added JSON response check
- ✅ Returns `401` for API requests instead of redirecting
- ✅ Preserves web redirect functionality

### `/Makefile`
- ✅ Updated `push-backoffice` target to deploy:
  - Controller
  - Middleware
  - Views (login + index)
  - Routes (api.php + web.php)
  - Bootstrap config
  - Documentation
- ✅ Updated `backoffice-test` to use `/api/backoffice/`

## URLs Reference

### Local Development
```
GET  http://localhost:8000/api/backoffice/
POST http://localhost:8000/api/backoffice/authenticate
GET  http://localhost:8000/api/backoffice/dashboard
POST http://localhost:8000/api/backoffice/command/{command}
```

### Production
```
GET  https://yaquoicesoir.prigent.site/api/backoffice/
POST https://yaquoicesoir.prigent.site/api/backoffice/authenticate
GET  https://yaquoicesoir.prigent.site/api/backoffice/dashboard
POST https://yaquoicesoir.prigent.site/api/backoffice/command/tv:update
```

## Deployment Instructions

### 1. Local (if mounted to production)
```bash
make push-backoffice
```

### 2. Production Server
```bash
# SSH into production
ssh user@server

# Navigate to API directory
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Clear all caches
php artisan cache:clear
php artisan config:clear
php artisan view:clear

# Rebuild caches
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Restart PHP-FPM
sudo systemctl restart php-fpm
```

### 3. Test
```bash
# Test login form
curl https://yaquoicesoir.prigent.site/api/backoffice/

# Test authentication
curl -X POST https://yaquoicesoir.prigent.site/api/backoffice/authenticate \
  -d "password=DansTonCulMaPoule!"

# Test in browser
https://yaquoicesoir.prigent.site/api/backoffice/
```

## Route Structure

```
/api/                                    # API root
├── /programmes                          # TV programmes endpoint
└── /backoffice                         # Backoffice dashboard
    ├── GET  /                          # Login form (no auth)
    ├── POST /authenticate              # Login endpoint (no auth)
    ├── GET  /dashboard                 # Dashboard (requires auth)
    ├── POST /command/{command}         # Execute artisan command
    ├── POST /images                    # Download program images
    └── POST /logout                    # Logout
```

## Testing Checklist

- [ ] ✅ Backoffice login form loads at `/api/backoffice/`
- [ ] ✅ Authentication works (password validation)
- [ ] ✅ Dashboard displays after auth
- [ ] ✅ Command execution buttons work
- [ ] ✅ No 404 errors
- [ ] ✅ No syntax errors in Laravel logs

## Possible Issues & Solutions

### Issue: Still getting 404
**Solution:**
1. Clear Laravel caches: `php artisan cache:clear && php artisan config:clear`
2. Rebuild caches: `php artisan config:cache && php artisan route:cache`
3. Check logs: `tail -50 storage/logs/laravel.log`
4. Verify files exist: `ls -la app/Http/Controllers/BackofficeController.php`

### Issue: Session not persisting
**Solution:**
- Check `SESSION_DRIVER` in `.env` (should be `file`)
- Verify `storage/framework/sessions/` is writable
- Check cookie settings in config

### Issue: Commands not executing
**Solution:**
1. Check command exists: `php artisan list`
2. Test manually: `php artisan tv:update`
3. Check process timeout in BackofficeController

## Database Connection Fix

If still getting MySQL connection errors:
1. Use `localhost` instead of `127.0.0.1` in `.env`
2. Check `.env` syntax (no corrupted `<current_datetime>` tags)
3. Test connection: `php artisan db:show`

```bash
# Clean .env if corrupted
python3 << 'EOF'
import re
with open('.env', 'r') as f:
    lines = f.readlines()
clean = [l.rstrip() for l in lines if l.strip() and '<' not in l and '>' not in l and re.match(r'^[A-Z_][A-Z0-9_]*=', l.rstrip())]
open('.env', 'w').write('\n'.join(clean) + '\n')
EOF
```

## Commit Reference

```
commit cdbc1ec
Author: YaQuoiCeSoir
Date:   [current timestamp]

fix: backoffice routes now work with /api/ prefix
- Move backoffice routes from web.php to api.php
- Update BackofficeAuth middleware for API requests
- Update Makefile with complete file deployment
- Fix backoffice-test URL
```
