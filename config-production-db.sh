#!/bin/bash
# Production Database Configuration Test & Fix

set -e

echo "🔧 YaQuoiCeSoir Production DB Configuration"
echo "============================================"
echo ""

# Configuration
DB_HOST="localhost"
DB_PORT="3306"
DB_NAME="yaquoicesoir"
DB_USER="yaquoicesoir"
DB_PASS="REDACTED_TVDB_PASSWORD"

PRODUCTION_PATH="./production/backend"
LARAVEL_ENV_FILE="$PRODUCTION_PATH/.env"

echo "📋 Configuration trouvée:"
echo "  DB_HOST: $DB_HOST (Socket Unix - Plus rapide!)"
echo "  DB_PORT: $DB_PORT"
echo "  DB_NAME: $DB_NAME"
echo "  DB_USER: $DB_USER"
echo ""

# Test 1: Check if production directory exists
echo "1️⃣  Vérification du répertoire production..."
if [ -d "$PRODUCTION_PATH" ]; then
    echo "✅ Répertoire production trouvé: $PRODUCTION_PATH"
else
    echo "❌ Répertoire production NOT trouvé: $PRODUCTION_PATH"
    exit 1
fi

# Test 2: Check MySQL connection
echo ""
echo "2️⃣  Test de connexion MySQL..."
if command -v mysql &> /dev/null; then
    if mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" -e "SELECT 1;" &>/dev/null 2>&1; then
        echo "✅ Connexion MySQL réussie! (localhost - Socket Unix)"
    else
        echo "❌ Connexion MySQL échouée!"
        echo "   Vérifiez:"
        echo "   - MySQL est actif: sudo systemctl status mysql"
        echo "   - Credentials corrects"
        exit 1
    fi
else
    echo "⚠️  MySQL client non trouvé"
fi

# Test 3: Create or update .env file for Laravel
echo ""
echo "3️⃣  Configuration du fichier .env pour Laravel..."

if [ ! -f "$LARAVEL_ENV_FILE" ]; then
    echo "📝 Création du fichier .env..."
    cat > "$LARAVEL_ENV_FILE" << ENVFILE
APP_NAME="YaQuoiCeSoir Backend"
APP_ENV=production
APP_DEBUG=false
APP_URL=https://yaquoicesoir.prigent.site
APP_KEY=

LOG_CHANNEL=single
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

MAIL_MAILER=log
MAIL_FROM_ADDRESS="api@yaquoicesoir.prigent.site"
MAIL_FROM_NAME="YaQuoiCeSoir"

VITE_ASSET_URL=
ENVFILE
    echo "✅ Fichier .env créé avec DB_HOST=localhost"
else
    echo "📝 Mise à jour du fichier .env existant..."
    # Update or add DB credentials
    grep -q "^DB_HOST=" "$LARAVEL_ENV_FILE" && sed -i "s/^DB_HOST=.*/DB_HOST=$DB_HOST/" "$LARAVEL_ENV_FILE" || echo "DB_HOST=$DB_HOST" >> "$LARAVEL_ENV_FILE"
    grep -q "^DB_DATABASE=" "$LARAVEL_ENV_FILE" && sed -i "s/^DB_DATABASE=.*/DB_DATABASE=$DB_NAME/" "$LARAVEL_ENV_FILE" || echo "DB_DATABASE=$DB_NAME" >> "$LARAVEL_ENV_FILE"
    grep -q "^DB_USERNAME=" "$LARAVEL_ENV_FILE" && sed -i "s/^DB_USERNAME=.*/DB_USERNAME=$DB_USER/" "$LARAVEL_ENV_FILE" || echo "DB_USERNAME=$DB_USER" >> "$LARAVEL_ENV_FILE"
    grep -q "^DB_PASSWORD=" "$LARAVEL_ENV_FILE" && sed -i "s/^DB_PASSWORD=.*/DB_PASSWORD=$DB_PASS/" "$LARAVEL_ENV_FILE" || echo "DB_PASSWORD=$DB_PASS" >> "$LARAVEL_ENV_FILE"
    echo "✅ Fichier .env mis à jour avec DB_HOST=localhost"
fi

# Test 4: Check Laravel can connect
echo ""
echo "4️⃣  Test de connexion Laravel..."
cd "$PRODUCTION_PATH"

if php artisan tinker --execute "DB::connection()->getPdo();" &>/dev/null 2>&1; then
    echo "✅ Laravel peut se connecter à la BD!"
else
    echo "⚠️  Test Laravel échoué"
    echo "   Vérifiez les logs: tail -f storage/logs/laravel.log"
fi

# Test 5: Run migrations if needed
echo ""
echo "5️⃣  Vérification des migrations..."
if php artisan migrate:status &>/dev/null 2>&1; then
    echo "✅ Migrations OK"
else
    echo "📋 Exécution des migrations..."
    php artisan migrate --force || echo "⚠️  Migrations échouées"
fi

# Test 6: Test API
echo ""
echo "6️⃣  Test de l'API..."
TEST_URL="https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-06"
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$TEST_URL")
if [ "$HTTP_CODE" == "200" ]; then
    echo "✅ API répond correctement (HTTP 200)"
    curl -s "$TEST_URL" | head -100
else
    echo "⚠️  API retourne HTTP $HTTP_CODE"
    echo "   Logs: tail -f storage/logs/laravel.log"
fi

echo ""
echo "============================================"
echo "✅ Configuration complète!"
echo ""
echo "📚 Prochaines étapes:"
echo "1. Vérifier les logs: tail -f $PRODUCTION_PATH/storage/logs/laravel.log"
echo "2. Tester l'API: curl $TEST_URL"
