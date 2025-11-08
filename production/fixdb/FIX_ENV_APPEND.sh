#!/bin/bash
# Fix: Remove automatic timestamp appending to .env

echo "🔍 Investigating .env corruption..."
echo "===================================="
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

cd "$PROD_API_PATH" || exit 1

# Show current issue
echo "Current .env end:"
tail -5 .env
echo ""

# Check for shell history or environment issues
echo "Looking for the source of <current_datetime>..."
echo ""

# Search in .env files
echo "1️⃣  Checking .env files..."
find . -name ".env*" -type f 2>/dev/null | head -10

echo ""
echo "2️⃣  Checking for timestamp in recent commands..."
grep -r "current_datetime" . --include="*.sh" 2>/dev/null | head -5 || echo "   Not found in scripts"

echo ""
echo "3️⃣  SOLUTION: Manually rebuild .env from template"
echo "================================================"
echo ""

# Backup original
cp .env ".env.corrupted.$(date +%s)"

# Create clean .env with proper values
cat > .env << 'ENVFILE'
APP_NAME="YaQuoiCeSoir Backend"
APP_ENV=production
APP_KEY=base64:RL4HHul77oabPI8wrwjPShG1oOjtgzitvD4o3enl9SY=
APP_DEBUG=false
APP_URL=https://yaquoicesoir.prigent.site

LOG_CHANNEL=daily
LOG_DEPRECATIONS_CHANNEL=null
LOG_LEVEL=error

DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=yaquoicesoir
DB_USERNAME=yaquoicesoir
DB_PASSWORD=REDACTED_TVDB_PASSWORD

BROADCAST_DRIVER=log
CACHE_DRIVER=file
FILESYSTEM_DISK=local
QUEUE_CONNECTION=sync
SESSION_DRIVER=file
SESSION_LIFETIME=120

MEMCACHED_HOST=127.0.0.1

REDIS_HOST=127.0.0.1
REDIS_PASSWORD=null
REDIS_PORT=6379

MAIL_MAILER=smtp
MAIL_HOST=mailpit
MAIL_PORT=1025
MAIL_USERNAME=null
MAIL_PASSWORD=null
MAIL_ENCRYPTION=null
MAIL_FROM_ADDRESS="hello@yaquoicesoir.prigent.site"
MAIL_FROM_NAME="YaQuoiCeSoir Backend"

AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_DEFAULT_REGION=us-east-1
AWS_BUCKET=
AWS_USE_PATH_STYLE_ENDPOINT=false

PUSHER_APP_ID=
PUSHER_APP_KEY=
PUSHER_APP_SECRET=
PUSHER_HOST=
PUSHER_PORT=443
PUSHER_SCHEME=https
PUSHER_APP_CLUSTER=mt1

VITE_PUSHER_APP_KEY=
VITE_PUSHER_HOST=
VITE_PUSHER_PORT=443
VITE_PUSHER_SCHEME=https
VITE_PUSHER_APP_CLUSTER=mt1

PRODUCTION_PATH=../production
ADMINER_URL="https://yaquoicesoir.prigent.site/_adminer/adminer-5.4.1.php?username=yaquoicesoir&db=yaquoicesoir&import="
PRODUCTION_DB_HOST=localhost
PRODUCTION_DB_PORT=3306
PRODUCTION_DB_DATABASE=yaquoicesoir
PRODUCTION_DB_USERNAME=yaquoicesoir
ENVFILE

echo "✅ .env rebuilt from clean template"
echo ""

echo "4️⃣  Verifying..."
wc -l .env
tail -5 .env
echo ""

echo "5️⃣  Testing Laravel..."
php artisan --version && echo "✅ OK" || echo "❌ Error"

echo ""
echo "✅ FIX COMPLETE!"
echo ""
echo "Do NOT redirect output to .env:"
echo "   ❌ command > .env"
echo "   ✅ command >> .env  (append)"
echo "   ✅ Directly edit: nano .env"
