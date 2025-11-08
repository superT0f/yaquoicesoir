#!/bin/bash
# Fix Specific PUSHER_PORT Error in .env

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

echo "🔧 Fixing PUSHER_PORT in .env"
echo "=============================="

cd "$PROD_API_PATH" || exit 1

# Backup
cp .env .env.backup.$(date +%s)
echo "✅ Backup created"

# The problem line: PUSHER_PORT="${PUSHER_PORT}"te
# Should be: PUSHER_PORT=443

echo "Before:"
grep PUSHER_PORT .env || echo "(not found)"

# Fix it
sed -i 's/PUSHER_PORT=.*/PUSHER_PORT=443/' .env

echo ""
echo "After:"
grep PUSHER_PORT .env

echo ""
echo "Testing Laravel..."
php artisan --version && echo "✅ Laravel OK" || echo "❌ Error"

echo ""
echo "Clearing caches..."
php artisan cache:clear 2>&1 | tail -1
php artisan config:clear 2>&1 | tail -1
php artisan config:cache 2>&1 | tail -1

echo ""
echo "✅ Done!"
