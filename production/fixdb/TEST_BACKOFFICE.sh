#!/bin/bash
# Test Backoffice Availability

echo "🧪 Testing Backoffice"
echo "===================="
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"
BACKOFFICE_URL="https://yaquoicesoir.prigent.site/backoffice"

cd "$PROD_API_PATH" || exit 1

echo "1️⃣  Testing if backoffice route exists..."
php artisan route:list 2>/dev/null | grep -i backoffice
if [ $? -eq 0 ]; then
    echo "✅ Route found"
else
    echo "❌ Route NOT found!"
    echo ""
    echo "Showing all routes:"
    php artisan route:list 2>/dev/null | head -30
    exit 1
fi

echo ""
echo "2️⃣  Testing controller..."
if php artisan tinker --execute "echo class_exists('App\\Http\\Controllers\\BackofficeController') ? '✅ Found' : '❌ Not found'" 2>/dev/null | grep -q "✅"; then
    echo "✅ Controller exists"
else
    echo "❌ Controller not found"
fi

echo ""
echo "3️⃣  Testing view..."
if [ -f "resources/views/backoffice/index.blade.php" ]; then
    echo "✅ View file exists"
    wc -l resources/views/backoffice/index.blade.php
else
    echo "❌ View file missing"
fi

echo ""
echo "4️⃣  Testing HTTP connection..."
RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" "$BACKOFFICE_URL")
echo "HTTP Status: $RESPONSE"

if [ "$RESPONSE" = "200" ]; then
    echo "✅ Backoffice is accessible!"
elif [ "$RESPONSE" = "404" ]; then
    echo "❌ 404 Not Found"
    echo ""
    echo "Try: php artisan route:cache"
elif [ "$RESPONSE" = "500" ]; then
    echo "❌ 500 Server Error"
    echo ""
    echo "Check logs: tail -50 storage/logs/laravel.log"
else
    echo "⚠️  Unexpected status"
fi

echo ""
echo "5️⃣  Curl response (first 30 lines):"
curl -s "$BACKOFFICE_URL" | head -30

echo ""
echo "6️⃣  Check logs for errors..."
if [ -f "storage/logs/laravel.log" ]; then
    echo "Recent errors:"
    grep -i "error\|exception" storage/logs/laravel.log | tail -5 || echo "   (none)"
fi
