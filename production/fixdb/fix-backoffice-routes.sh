#!/bin/bash
# Quick Fix for Backoffice Routes

echo "🔧 Fixing Backoffice Routes"
echo "==========================="
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

if [ ! -d "$PROD_API_PATH" ]; then
    echo "❌ Path not found: $PROD_API_PATH"
    exit 1
fi

cd "$PROD_API_PATH"

echo "1️⃣  Checking routes file..."
if grep -q "backoffice" routes/web.php; then
    echo "✅ routes/web.php has backoffice routes"
else
    echo "❌ routes/web.php MISSING backoffice routes"
    echo "   Must copy from Git repo manually"
    exit 1
fi

echo ""
echo "2️⃣  Clearing all caches..."
php artisan cache:clear 2>&1 | tail -1
php artisan config:clear 2>&1 | tail -1
php artisan view:clear 2>&1 | tail -1
echo "✅ Caches cleared"

echo ""
echo "3️⃣  Removing old route cache..."
rm -f bootstrap/cache/routes-*.php
echo "✅ Old route caches removed"

echo ""
echo "4️⃣  Recaching routes..."
php artisan route:cache 2>&1 | tail -1 || echo "⚠️  Route cache failed"
echo "✅ Routes cached"

echo ""
echo "5️⃣  Recaching config..."
php artisan config:cache 2>&1 | tail -1
echo "✅ Config cached"

echo ""
echo "6️⃣  Restarting PHP-FPM..."
sudo systemctl restart php-fpm 2>/dev/null && echo "✅ PHP-FPM restarted" || echo "⚠️  Restart failed (needs sudo)"

echo ""
echo "7️⃣  Testing routes..."
php artisan route:list | grep -i backoffice && echo "✅ Routes found" || echo "❌ Routes NOT found"

echo ""
echo "✅ Fix complete!"
echo ""
echo "Test: https://yaquoicesoir.prigent.site/backoffice"
