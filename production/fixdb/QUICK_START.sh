#!/bin/bash
# 🚀 QUICK START: Deploy Backoffice in One Command

echo "🚀 YaQuoiCeSoir Backoffice - Quick Start"
echo "========================================"
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"
PROD_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs"

cd "$PROD_API_PATH" || exit 1

echo "📍 Working in: $PROD_API_PATH"
echo ""

# Step 1: Clean .env
echo "1️⃣  Cleaning .env..."
cp .env .env.backup.$(date +%s)
sed -i '/<current_datetime>/d' .env
sed -i '/<.*>/d' .env
echo "✅ .env cleaned"

# Step 2: Test Laravel
echo ""
echo "2️⃣  Testing Laravel..."
if ! php artisan --version 2>&1 | grep -q "Laravel"; then
    echo "❌ Laravel error!"
    exit 1
fi
echo "✅ Laravel works"

# Step 3: Verify backoffice files
echo ""
echo "3️⃣  Checking backoffice files..."
if [ ! -f "app/Http/Controllers/BackofficeController.php" ]; then
    echo "❌ BackofficeController.php missing!"
    exit 1
fi
if [ ! -f "resources/views/backoffice/index.blade.php" ]; then
    echo "❌ index.blade.php missing!"
    exit 1
fi
echo "✅ All files present"

# Step 4: Clear caches
echo ""
echo "4️⃣  Clearing caches..."
php artisan cache:clear 2>&1 | tail -1
php artisan config:clear 2>&1 | tail -1
php artisan view:clear 2>&1 | tail -1
echo "✅ Caches cleared"

# Step 5: Recache
echo ""
echo "5️⃣  Recaching configuration..."
php artisan config:cache 2>&1 | tail -1
php artisan route:cache 2>&1 | tail -1
echo "✅ Caches rebuilt"

# Step 6: Restart PHP-FPM
echo ""
echo "6️⃣  Restarting PHP-FPM..."
if sudo systemctl restart php-fpm 2>/dev/null; then
    echo "✅ PHP-FPM restarted"
else
    echo "⚠️  PHP-FPM restart failed (requires sudo)"
    echo "   Run manually: sudo systemctl restart php-fpm"
fi

# Step 7: Verify
echo ""
echo "7️⃣  Verification..."
if php artisan route:list 2>/dev/null | grep -q "backoffice"; then
    echo "✅ Backoffice route found"
else
    echo "⚠️  Route not found, may need restart"
fi

# Summary
echo ""
echo "========================================"
echo "✅ DEPLOYMENT COMPLETE!"
echo ""
echo "🧪 Test URLs:"
echo "   https://yaquoicesoir.prigent.site/backoffice"
echo ""
echo "📊 If issues:"
echo "   tail -50 storage/logs/laravel.log"
echo ""
echo "🎛️  Available commands:"
echo "   - /backoffice"
echo "   - /backoffice/command/db:show"
echo "   - /backoffice/command/tv:update"
echo ""
