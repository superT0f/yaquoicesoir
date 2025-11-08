# Production Issues - Fixes & Troubleshooting

## Current Issues Status

### ✅ FIXED - GitLab Pages Build Failure
**Error**: `Could not find gem 'jekyll-theme-cayman'`
**Fix**: Removed unused gem dependency from Gemfile
**Status**: ✅ Fixed in commit 86cacae

### ✅ FIXED - Backoffice 404 Error  
**Error**: `/api/backoffice/` returns 404
**Root Cause**: .htaccess routing wasn't correctly forwarding `/api/*` requests to Laravel
**Fix**: Updated `config/.htaccess.production` to properly route API requests
**Status**: ✅ Fixed in commit 86cacae

### ⚠️ IN PROGRESS - .env Corruption on Production
**Error**: `Failed to parse dotenv file. Encountered unexpected whitespace at ["${PUSHER_PORT}"te]`
**Root Cause**: `.env` file has corruption tags like `<current_datetime>` appended
**Temporary Fix**: Run `/production/fixdb/FIX_ENV_APPEND.sh` or `/production/fixdb/clean-env-now.sh`
**Permanent Fix**: Redeploy with corrected Makefile deployment

---

## Deployment Steps - DO THIS IN ORDER

### Step 1: Prepare Local Changes (DONE)
```bash
make backoffice-verify    # Verify all files present
```

### Step 2: Deploy to ./production/
```bash
# Mount production folder (if not already mounted)
make mount

# Push files to production
make push-backoffice      # Deploys backoffice files
make push                 # Deploys all frontend & backend
```

### Step 3: Deploy to Production Server

#### Option A: Using Deploy Script (RECOMMENDED)
```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs
bash fixdb/FINAL_DEPLOY.sh
```

#### Option B: Manual Deployment
```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# 1. Clean .env of corruption
python3 << 'EOF'
import re
with open('.env', 'r') as f:
    lines = f.readlines()
clean = [l.rstrip() for l in lines 
         if l.strip() and '<' not in l and '>' not in l 
         and re.match(r'^[A-Z_][A-Z0-9_]*=', l.rstrip())]
with open('.env', 'w') as f:
    f.write('\n'.join(clean) + '\n')
print("✓ .env cleaned")
EOF

# 2. Clear all caches
php artisan cache:clear
php artisan config:clear
php artisan view:clear
php artisan route:clear

# 3. Rebuild caches (ignore warnings about corrupted .env during this)
php artisan config:cache
php artisan route:cache
php artisan view:cache

# 4. Verify everything is working
php artisan route:list | grep backoffice

# 5. Test in browser
curl https://yaquoicesoir.prigent.site/api/backoffice/
```

---

## Testing After Deployment

### Test URLs
```
https://yaquoicesoir.prigent.site/api/backoffice/        # Login page (empty form)
https://yaquoicesoir.prigent.site/api/backoffice/command/xmltv:import  # Command route
```

### Login Credentials
Default password: `DansTonCulMaPoule!` (from .env `BACKOFFICE_PASSWORD`)

### Common Issues & Fixes

#### Issue: Still getting 404 on /api/backoffice/
1. Check .htaccess is deployed: `cat production/.htaccess | head -10`
2. Check Laravel routes: `php artisan route:list | grep backoffice`
3. Check PHP-FPM is running: `systemctl status php-fpm`
4. Check web server config points to `production/api/public`

#### Issue: BackofficeController syntax error
1. Verify file syntax: `php -l production/api/app/Http/Controllers/BackofficeController.php`
2. Check file permissions: `ls -la production/api/app/Http/Controllers/BackofficeController.php`
3. Re-copy file: `cp backend/app/Http/Controllers/BackofficeController.php production/api/app/Http/Controllers/`

#### Issue: .env parse error persists
1. Manually verify .env: `cat production/api/.env | tail -20`
2. Look for `<` or `>` characters: `grep -E '<|>' production/api/.env`
3. If found, remove them or run: `bash production/fixdb/clean-env-now.sh`

#### Issue: Parser error when accessing backoffice
1. Check recent errors: `tail -50 production/api/storage/logs/laravel.log`
2. Look for syntax errors in recent commits
3. Re-copy controllers: `cp -r backend/app/Http/Controllers/* production/api/app/Http/Controllers/`

---

## Future Prevention

### To Prevent .env Corruption
- Never use bash redirects (`>`) to .env, always append (`>>`)
- Never use environment variables in redirect commands
- Always verify .env syntax after changes: `php -r "require '.env'; echo 'OK'"`

### To Prevent Broken Routes
- Always run `php artisan route:list | grep backoffice` after deployment
- Keep .htaccess files in sync between local and production
- Test locally before pushing: `cd backend && php artisan serve`

### To Prevent Parser Errors
- Always lint PHP files: `php -l filename.php`
- Use git hooks to prevent bad commits: `git commit -m "message"` triggers linting
- Test backoffice locally before pushing

---

## Quick Deployment Command

When everything is ready:
```bash
cd /home/tof/project/yaquoicesoir
make mount              # Mount production
make backoffice-verify  # Verify files
make push-backoffice    # Deploy backoffice
make backoffice-test    # Show test URLs
```

Then SSH to production and run:
```bash
bash /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/fixdb/FINAL_DEPLOY.sh
```
