#!/bin/bash
# 🚀 FINAL DEPLOYMENT - Complete Setup

echo "🚀 FINAL BACKOFFICE DEPLOYMENT"
echo "=============================="
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

cd "$PROD_API_PATH" || exit 1

# Step 1: Verify files
echo "1️⃣  Verify backoffice files..."
if [ ! -f "app/Http/Controllers/BackofficeController.php" ] || [ ! -f "resources/views/backoffice/index.blade.php" ]; then
    echo "❌ Files missing!"
    exit 1
fi
echo "✅ Files present"

# Step 2: Check .env
echo ""
echo "2️⃣  Check .env integrity..."
if grep -q '<current_datetime>\|<\|>' .env; then
    echo "❌ .env corrupted! Run: bash FIX_ENV_APPEND.sh"
    exit 1
fi
echo "✅ .env clean"

# Step 3: Clear all caches
echo ""
echo "3️⃣  Clear all caches..."
php artisan cache:clear 2>&1 | tail -1
php artisan config:clear 2>&1 | tail -1
php artisan view:clear 2>&1 | tail -1
php artisan route:forget 2>/dev/null || true
echo "✅ Caches cleared"

# Step 4: Rebuild caches
echo ""
echo "4️⃣  Rebuild caches..."
php artisan config:cache 2>&1 | tail -1
php artisan route:cache 2>&1 | tail -1
php artisan view:cache 2>&1 | tail -1
echo "✅ Caches rebuilt"

# Step 5: Check routes
echo ""
echo "5️⃣  Check routes registered..."
ROUTE_COUNT=$(php artisan route:list 2>/dev/null | grep -c "backoffice")
if [ "$ROUTE_COUNT" -gt 0 ]; then
    echo "✅ $ROUTE_COUNT backoffice route(s) found"
    php artisan route:list 2>/dev/null | grep backoffice | head -3
else
    echo "❌ No backoffice routes!"
    exit 1
fi

# Step 6: Restart PHP-FPM
echo ""
echo "6️⃣  Restart PHP-FPM..."
sudo systemctl restart php-fpm 2>/dev/null && echo "✅ Restarted" || echo "⚠️  Manual restart needed: sudo systemctl restart php-fpm"

# Step 7: Wait a bit
sleep 2

# Step 8: Test
echo ""
echo "7️⃣  Test backoffice..."
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" "https://yaquoicesoir.prigent.site/backoffice")
echo "HTTP Status: $RESPONSE"

if [ "$RESPONSE" = "200" ]; then
    echo "✅ BACKOFFICE IS WORKING!"
    echo ""
    echo "🎉 SUCCESS! Open:"
    echo "   https://yaquoicesoir.prigent.site/backoffice"
elif [ "$RESPONSE" = "404" ]; then
    echo "❌ Still 404 - routes may not be cached"
    echo ""
    echo "Try: php artisan route:cache && sudo systemctl restart php-fpm"
else
    echo "⚠️  Status: $RESPONSE"
    echo ""
    echo "Check logs: tail -50 storage/logs/laravel.log"
fi

echo ""
echo "✅ DEPLOYMENT COMPLETE!"
