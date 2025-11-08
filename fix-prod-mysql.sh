#!/bin/bash
# Fix MySQL Connection in Production .env

echo "🔧 Fixing Production MySQL Connection"
echo "====================================="
echo ""

# Le chemin de la prod sur le serveur
PROD_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

echo "📍 Checking production path: $PROD_PATH"
echo ""

# Vérifier que le répertoire existe
if [ ! -d "$PROD_PATH" ]; then
    echo "❌ Production path not found: $PROD_PATH"
    echo ""
    echo "Try running this on the production server:"
    echo "cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"
    echo "bash ~/fix-prod-mysql.sh"
    exit 1
fi

# Vérifier le .env
if [ ! -f "$PROD_PATH/.env" ]; then
    echo "❌ .env file not found at: $PROD_PATH/.env"
    exit 1
fi

echo "1️⃣  Current .env configuration:"
echo "================================"
cat "$PROD_PATH/.env" | grep -E "DB_HOST|DB_DATABASE|DB_USERNAME|DB_PASSWORD" || echo "DB variables not found"
echo ""

# Check for 127.0.0.1
if grep -q "DB_HOST=127.0.0.1" "$PROD_PATH/.env"; then
    echo "⚠️  Found: DB_HOST=127.0.0.1"
    echo "❌ This will NOT work on this server!"
    echo ""
    echo "2️⃣  Fixing..."
    
    # Backup first
    cp "$PROD_PATH/.env" "$PROD_PATH/.env.backup.$(date +%Y%m%d-%H%M%S)"
    echo "✅ Backup created"
    
    # Replace 127.0.0.1 with localhost
    sed -i 's/DB_HOST=127\.0\.0\.1/DB_HOST=localhost/g' "$PROD_PATH/.env"
    echo "✅ Changed DB_HOST to localhost"
    
elif grep -q "DB_HOST=localhost" "$PROD_PATH/.env"; then
    echo "✅ Already using: DB_HOST=localhost"
else
    echo "❓ DB_HOST not found in .env"
    echo "   Adding DB_HOST=localhost..."
    echo "DB_HOST=localhost" >> "$PROD_PATH/.env"
    echo "✅ Added DB_HOST=localhost"
fi

echo ""
echo "3️⃣  Verifying .env:"
echo "==================="
cat "$PROD_PATH/.env" | grep -E "DB_HOST|DB_DATABASE|DB_USERNAME|DB_PASSWORD"
echo ""

# Clear cache to apply changes
echo "4️⃣  Clearing caches..."
cd "$PROD_PATH"
php artisan cache:clear 2>/dev/null && echo "✅ Cache cleared"
php artisan config:clear 2>/dev/null && echo "✅ Config cleared"
php artisan config:cache 2>/dev/null && echo "✅ Config cached"

echo ""
echo "5️⃣  Testing MySQL connection..."
mysql -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;" 2>&1
if [ $? -eq 0 ]; then
    echo "✅ MySQL connection successful!"
else
    echo "❌ MySQL connection failed"
fi

echo ""
echo "6️⃣  Testing Laravel..."
php artisan db:show 2>&1 | head -10

echo ""
echo "7️⃣  Testing API..."
curl -s "https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-08" | head -100

echo ""
echo "====================================="
echo "✅ Fix complete!"
echo ""
echo "If API still fails, check:"
echo "  - tail -f storage/logs/laravel.log"
echo "  - sudo systemctl status mysql"
