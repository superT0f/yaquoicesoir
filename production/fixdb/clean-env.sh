#!/bin/bash
# Clean Invalid Lines from .env

echo "🧹 Cleaning .env file"
echo "===================="
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

cd "$PROD_API_PATH" || exit 1

# Backup
cp .env .env.backup.$(date +%s)
echo "✅ Backup created"

echo ""
echo "Removing invalid lines..."

# Remove lines with invalid XML/HTML tags
sed -i '/<current_datetime>/d' .env
sed -i '/<\/current_datetime>/d' .env
sed -i '/<.*>/d' .env

# Remove blank lines at end
sed -i -e :a -e '/^\s*$/d;N;ba' .env

echo "✅ Cleaned"

echo ""
echo "Current .env (last 10 lines):"
tail -10 .env

echo ""
echo "Testing Laravel..."
php artisan --version && echo "✅ Laravel OK" || echo "❌ Error"

echo ""
echo "Clearing caches..."
php artisan cache:clear 2>&1 | grep -i "cache cleared" && echo "✅ OK" || echo "⚠️  Error"
php artisan config:cache 2>&1 | grep -i "config" && echo "✅ OK" || echo "⚠️  Error"

echo ""
echo "✅ Done!"
