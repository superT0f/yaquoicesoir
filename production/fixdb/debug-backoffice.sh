#!/bin/bash
# Debug Backoffice Issues

echo "🔍 YaQuoiCeSoir Backoffice Debug"
echo "================================"
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

if [ ! -d "$PROD_API_PATH" ]; then
    echo "❌ Path not found: $PROD_API_PATH"
    exit 1
fi

cd "$PROD_API_PATH"

echo "1️⃣  Checking route configuration..."
echo "===================================="
if grep -q "backoffice" routes/web.php; then
    echo "✅ Routes include backoffice"
    grep -A 3 "backoffice" routes/web.php | head -10
else
    echo "❌ Routes do NOT include backoffice"
    echo "   Fix: Ensure routes/web.php has the backoffice routes"
    exit 1
fi

echo ""
echo "2️⃣  Checking controller..."
echo "============================"
if [ -f "app/Http/Controllers/BackofficeController.php" ]; then
    echo "✅ BackofficeController.php exists"
    wc -l app/Http/Controllers/BackofficeController.php
else
    echo "❌ BackofficeController.php NOT found"
    exit 1
fi

echo ""
echo "3️⃣  Checking views..."
echo "======================="
if [ -f "resources/views/backoffice/index.blade.php" ]; then
    echo "✅ index.blade.php exists"
    wc -l resources/views/backoffice/index.blade.php
else
    echo "❌ index.blade.php NOT found"
    exit 1
fi

echo ""
echo "4️⃣  Testing Laravel routes..."
echo "==============================="
php artisan route:list | grep backoffice

echo ""
echo "5️⃣  Checking .htaccess..."
echo "=========================="
if [ -f "public/.htaccess" ]; then
    echo "✅ .htaccess exists"
    grep -c "RewriteRule" public/.htaccess | xargs -I {} echo "   Rewrite rules: {}"
else
    echo "❌ .htaccess NOT found"
fi

echo ""
echo "6️⃣  Testing Laravel artisan..."
echo "==============================="
php artisan --version
php artisan config:clear 2>&1 | tail -1

echo ""
echo "7️⃣  Cache status..."
echo "==================="
ls -lh bootstrap/cache/config.php 2>/dev/null && echo "✅ Config cache exists" || echo "⚠️  No config cache"
ls -lh bootstrap/cache/routes-v7.php 2>/dev/null && echo "✅ Routes cache exists" || echo "⚠️  No routes cache"

echo ""
echo "8️⃣  Testing direct route..."
echo "============================"
echo "Checking if route can be accessed..."
curl -s https://yaquoicesoir.prigent.site/backoffice 2>&1 | head -20 | grep -q "DOCTYPE\|backoffice\|error" && echo "✅ Got response" || echo "⚠️  No response"

echo ""
echo "9️⃣  Laravel log (last errors)..."
echo "================================="
if [ -f "storage/logs/laravel.log" ]; then
    tail -10 storage/logs/laravel.log | grep -i "error\|exception" || echo "   No recent errors"
else
    echo "⚠️  No laravel.log found"
fi

echo ""
echo "✅ Debug complete!"
echo ""
echo "If backoffice doesn't work:"
echo "1. Check routes/web.php has backoffice routes"
echo "2. Run: php artisan cache:clear && php artisan config:cache"
echo "3. Run: php artisan route:cache"
echo "4. Restart PHP-FPM: sudo systemctl restart php-fpm"
echo "5. Check logs: tail -50 storage/logs/laravel.log"
