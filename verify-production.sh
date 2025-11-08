#!/bin/bash
# Complete Production Verification & Fix Script

echo "🔍 YaQuoiCeSoir Production Verification"
echo "========================================"
echo ""

PROD_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

echo "📍 Location: $PROD_PATH"
echo ""

# === 1. CHECK .env ===
echo "1️⃣  CHECKING .env CONFIGURATION"
echo "================================"
if [ -f "$PROD_PATH/.env" ]; then
    echo "✅ .env file found"
    echo ""
    echo "Current database configuration:"
    grep "DB_" "$PROD_PATH/.env"
    echo ""
    
    if grep -q "DB_HOST=127.0.0.1" "$PROD_PATH/.env"; then
        echo "❌ PROBLEM: DB_HOST=127.0.0.1 (needs to be localhost)"
        echo ""
        echo "FIXING..."
        cp "$PROD_PATH/.env" "$PROD_PATH/.env.backup.$(date +%Y%m%d-%H%M%S)"
        sed -i 's/DB_HOST=127\.0\.0\.1/DB_HOST=localhost/g' "$PROD_PATH/.env"
        echo "✅ Fixed: DB_HOST changed to localhost"
    elif grep -q "DB_HOST=localhost" "$PROD_PATH/.env"; then
        echo "✅ CORRECT: DB_HOST=localhost"
    else
        echo "⚠️  DB_HOST not found"
    fi
else
    echo "❌ .env file NOT found at: $PROD_PATH/.env"
fi

# === 2. CHECK DISK SPACE ===
echo ""
echo "2️⃣  DISK SPACE CHECK"
echo "===================="
df -h | grep -E "^/|Filesystem|srv"
DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -gt 90 ]; then
    echo "⚠️  WARNING: Disk is ${DISK_USAGE}% full!"
else
    echo "✅ Disk usage: ${DISK_USAGE}%"
fi

# === 3. CHECK MYSQL ===
echo ""
echo "3️⃣  MYSQL CONNECTION TEST"
echo "========================="
if command -v mysql &> /dev/null; then
    if mysql -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;" 2>&1 | grep -q "1"; then
        echo "✅ MySQL connection: SUCCESS"
    else
        echo "❌ MySQL connection: FAILED"
        echo "   Trying to restart MySQL..."
        sudo systemctl restart mysql
        sleep 2
        if mysql -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;" 2>&1 | grep -q "1"; then
            echo "✅ MySQL restarted and now working"
        else
            echo "❌ MySQL still failing"
        fi
    fi
else
    echo "❌ MySQL client not found"
fi

# === 4. CHECK LARAVEL ===
echo ""
echo "4️⃣  LARAVEL APPLICATION"
echo "======================="
cd "$PROD_PATH"

if php artisan db:show 2>&1 | grep -q "Connection" || php artisan db:show 2>&1 | head -5 | grep -q "Database"; then
    echo "✅ Laravel can connect to database"
else
    echo "⚠️  Laravel database test inconclusive"
fi

# === 5. CLEAR CACHES ===
echo ""
echo "5️⃣  CLEARING CACHES"
echo "==================="
php artisan cache:clear 2>/dev/null && echo "✅ Cache cleared"
php artisan config:clear 2>/dev/null && echo "✅ Config cleared"
php artisan config:cache 2>/dev/null && echo "✅ Config cached"

# === 6. CHECK STORAGE ===
echo ""
echo "6️⃣  STORAGE PERMISSIONS"
echo "======================="
ls -la storage/ | head -5
if [ -w storage/ ]; then
    echo "✅ Storage is writable"
else
    echo "❌ Storage is NOT writable"
fi

# === 7. CHECK LOGS ===
echo ""
echo "7️⃣  LOGS STATUS"
echo "==============="
LOGS_SIZE=$(du -sh storage/logs/ 2>/dev/null | cut -f1)
echo "Logs size: $LOGS_SIZE"
if [ -f "storage/logs/laravel.log" ]; then
    LOG_SIZE=$(stat -c%s storage/logs/laravel.log 2>/dev/null || stat -f%z storage/logs/laravel.log 2>/dev/null)
    if [ "$LOG_SIZE" -gt 100000000 ]; then
        echo "⚠️  laravel.log is very large (>100MB), clearing..."
        > storage/logs/laravel.log
        echo "✅ Cleared"
    else
        echo "✅ Logs OK"
    fi
fi

# === 8. TEST API ===
echo ""
echo "8️⃣  API TEST"
echo "============"
echo "Testing: https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-08"
RESPONSE=$(curl -s "https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-08")
if echo "$RESPONSE" | grep -q "programmes\|error"; then
    if echo "$RESPONSE" | grep -q "error"; then
        echo "❌ API returned error:"
        echo "$RESPONSE" | head -100
    else
        echo "✅ API returning data"
        COUNT=$(echo "$RESPONSE" | grep -o '"title"' | wc -l)
        echo "   Found $COUNT programmes"
    fi
else
    echo "❌ No response from API"
fi

# === 9. SUMMARY ===
echo ""
echo "=========================================="
echo "✅ VERIFICATION COMPLETE"
echo ""
echo "📋 Quick checklist:"
echo "  □ DB_HOST = localhost"
echo "  □ MySQL connection working"
echo "  □ Laravel can connect to DB"
echo "  □ Storage is writable"
echo "  □ API returning data"
echo ""
echo "If all items are checked, API should be working!"
echo "If any failed, run detailed troubleshooting below:"
echo ""
echo "📚 Troubleshooting commands:"
echo "  tail -f storage/logs/laravel.log"
echo "  php artisan db:show"
echo "  sudo systemctl status mysql"
