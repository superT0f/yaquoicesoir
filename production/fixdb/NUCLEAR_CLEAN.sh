#!/bin/bash
# 🔥 NUCLEAR CLEAN: Remove all junk from .env

echo "🔥 NUCLEAR CLEAN - Removing all invalid data from .env"
echo "======================================================"
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

cd "$PROD_API_PATH" || exit 1

# Backup
BACKUP_FILE=".env.backup.$(date +%s)"
cp .env "$BACKUP_FILE"
echo "✅ Backup: $BACKUP_FILE"

echo ""
echo "Step 1: Remove ALL lines with < or > characters..."
grep -v '<' .env | grep -v '>' > .env.tmp
mv .env.tmp .env
echo "✅ Removed XML/HTML tags"

echo ""
echo "Step 2: Remove empty lines at end..."
sed -i -e :a -e '/^\s*$/d;N;ba' .env
echo "✅ Removed empty lines"

echo ""
echo "Step 3: Remove duplicate lines..."
sort -u .env > .env.tmp
mv .env.tmp .env
echo "✅ Removed duplicates"

echo ""
echo "Step 4: Show current .env content..."
wc -l .env
echo ""
echo "Last 20 lines:"
tail -20 .env

echo ""
echo "Step 5: Test Laravel..."
if php artisan --version 2>&1 | grep -q "Laravel"; then
    echo "✅ Laravel works!"
else
    echo "❌ Laravel error!"
    php artisan --version
    exit 1
fi

echo ""
echo "Step 6: Clear caches..."
php artisan cache:clear 2>&1 | grep -i "cleared"
php artisan config:clear 2>&1 | grep -i "cleared"

echo ""
echo "Step 7: Recache..."
php artisan config:cache 2>&1 | tail -1
php artisan route:cache 2>&1 | tail -1

echo ""
echo "✅ NUCLEAR CLEAN COMPLETE!"
echo ""
echo "Backup saved as: $BACKUP_FILE"
echo ""
echo "Now run:"
echo "  sudo systemctl restart php-fpm"
echo "  curl https://yaquoicesoir.prigent.site/backoffice"
