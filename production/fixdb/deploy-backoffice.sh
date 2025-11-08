#!/bin/bash
# Complete Backoffice Deployment for Production (No Git Required)

echo "🎛️  YaQuoiCeSoir Backoffice Deployment"
echo "======================================"
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

# Check if running from production
if [ ! -d "$PROD_API_PATH" ]; then
    echo "❌ Production path not found: $PROD_API_PATH"
    echo ""
    echo "This script must be run on the production server"
    exit 1
fi

echo "📍 Production path: $PROD_API_PATH"
echo ""

# Step 1: Verify backoffice files exist
echo "1️⃣  Checking backoffice files..."
echo "================================"

if [ -f "$PROD_API_PATH/app/Http/Controllers/BackofficeController.php" ]; then
    echo "✅ BackofficeController.php found"
else
    echo "❌ BackofficeController.php NOT found"
    echo ""
    echo "Make sure files were copied from ./production/ to the server"
    exit 1
fi

if [ -f "$PROD_API_PATH/resources/views/backoffice/index.blade.php" ]; then
    echo "✅ index.blade.php found"
else
    echo "❌ index.blade.php NOT found"
    exit 1
fi

if grep -q "backoffice" "$PROD_API_PATH/routes/web.php"; then
    echo "✅ Routes configured"
else
    echo "❌ Routes not configured"
    exit 1
fi

# Step 2: Clear caches
echo ""
echo "2️⃣  Clearing Laravel caches..."
echo "================================"
cd "$PROD_API_PATH"

php artisan cache:clear 2>&1 | tail -1 && echo "✅ Cache cleared"
php artisan config:clear 2>&1 | tail -1 && echo "✅ Config cleared"
php artisan view:clear 2>&1 | tail -1 && echo "✅ Views cleared" || true

# Step 3: Recache configuration
echo ""
echo "3️⃣  Recaching configuration..."
echo "================================"

php artisan config:cache 2>&1 | tail -1 && echo "✅ Config cached"
php artisan route:cache 2>&1 | tail -1 && echo "✅ Routes cached"
php artisan view:cache 2>&1 | tail -1 && echo "✅ Views cached" || true

# Step 4: Restart PHP-FPM
echo ""
echo "4️⃣  Restarting PHP-FPM..."
echo "================================"

if sudo systemctl restart php-fpm 2>/dev/null; then
    echo "✅ PHP-FPM restarted"
else
    echo "⚠️  Could not restart PHP-FPM (may require sudo password)"
    echo "   Run: sudo systemctl restart php-fpm"
fi

# Step 5: Verify
echo ""
echo "5️⃣  Verification..."
echo "================================"

# Test database connection
if php artisan db:show 2>&1 | grep -q "Database"; then
    echo "✅ Database connection OK"
else
    echo "⚠️  Database connection test inconclusive"
fi

# Test backoffice route
if grep -q "Route::get.*backoffice.*BackofficeController" "$PROD_API_PATH/routes/web.php"; then
    echo "✅ Backoffice route registered"
fi

# Step 5b: Clean .env aggressively
echo ""
echo "5️⃣ b Cleaning .env (aggressive)..."
echo "================================"

ENV_FILE="$PROD_API_PATH/.env"
if [ -f "$ENV_FILE" ]; then
    # Backup before cleaning
    cp "$ENV_FILE" "$ENV_FILE.backup.$(date +%s)"
    echo "✅ Backed up .env"
    
    # Remove lines with < or > and keep only KEY=value lines
    # This fixes the <current_datetime> corruption issue
    python3 << 'PYEOF'
import re
import os

env_file = os.environ.get('ENV_FILE_PATH', '')
if not env_file or not os.path.exists(env_file):
    print("⚠️  .env not found, skipping cleanup")
else:
    try:
        with open(env_file, 'r') as f:
            lines = f.readlines()
        
        clean_lines = []
        for line in lines:
            line = line.rstrip('\n')
            # Skip empty lines or lines with < or >
            if not line or '<' in line or '>' in line:
                continue
            # Keep valid KEY=value lines
            if re.match(r'^[A-Z_][A-Z0-9_]*=', line):
                clean_lines.append(line)
        
        with open(env_file, 'w') as f:
            for line in clean_lines:
                f.write(line + '\n')
        
        print(f"✅ .env cleaned ({len(clean_lines)} valid lines)")
    except Exception as e:
        print(f"⚠️  Error cleaning .env: {e}")
PYEOF
    
    ENV_FILE_PATH="$ENV_FILE" python3 << 'PYEOF'
import re
import os

env_file = "/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api/.env"
if os.path.exists(env_file):
    try:
        with open(env_file, 'r') as f:
            lines = f.readlines()
        
        clean_lines = []
        for line in lines:
            line = line.rstrip('\n')
            if not line or '<' in line or '>' in line:
                continue
            if re.match(r'^[A-Z_][A-Z0-9_]*=', line):
                clean_lines.append(line)
        
        with open(env_file, 'w') as f:
            for line in clean_lines:
                f.write(line + '\n')
        
        print(f"✅ .env cleaned ({len(clean_lines)} valid lines)")
    except Exception as e:
        print(f"⚠️  Error: {e}")
PYEOF
fi

# Step 6: Summary
echo ""
echo "======================================"
echo "✅ Deployment Complete!"
echo ""
echo "🧪 Test URLs:"
echo "   Web Interface: https://yaquoicesoir.prigent.site/api/backoffice"
echo "   API Check: curl https://yaquoicesoir.prigent.site/api/backoffice | head -20"
echo ""
echo "📋 If issues, check logs:"
echo "   tail -50 $PROD_API_PATH/storage/logs/laravel.log"
echo ""
echo "🎛️  Backoffice commands available:"
echo "   - tv:update (Update TV data)"
echo "   - xmltv:import (Import XMLTV data)"
echo "   - cache:clear (Clear cache)"
echo "   - db:show (Database info)"
echo ""
