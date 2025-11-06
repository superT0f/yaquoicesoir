#!/bin/bash
# Production Emergency Fix - Disk Space + MySQL

echo "🚨 YaQuoiCeSoir Production Emergency Fix"
echo "=========================================="
echo ""

# Check disk space
echo "1️⃣  DISK SPACE CHECK"
echo "===================="
df -h | grep -E "^/|Filesystem"
echo ""

# Find large files/directories
echo "📁 Largest directories:"
du -sh /* 2>/dev/null | sort -rh | head -10
echo ""

# Check logs specifically
echo "📊 Laravel logs size:"
ls -lh storage/logs/ 2>/dev/null || echo "Logs directory not accessible"
echo ""

# Clean up logs
echo "2️⃣  CLEANING LOGS"
echo "================="
if [ -d "storage/logs" ]; then
    LOGS_SIZE=$(du -sh storage/logs/ | cut -f1)
    echo "Current logs size: $LOGS_SIZE"
    
    # Archive old logs
    echo "Archiving old logs..."
    find storage/logs/ -name "*.log" -mtime +7 -delete 2>/dev/null && echo "✅ Deleted logs older than 7 days"
    
    # Clear current log if very large
    if [ -f "storage/logs/laravel.log" ]; then
        SIZE=$(stat -f%z storage/logs/laravel.log 2>/dev/null || stat -c%s storage/logs/laravel.log 2>/dev/null)
        if [ "$SIZE" -gt 100000000 ]; then  # 100MB
            echo "Clearing large laravel.log..."
            > storage/logs/laravel.log
            echo "✅ Cleared laravel.log"
        fi
    fi
fi

# Clean cache
echo ""
echo "3️⃣  CLEANING CACHE"
echo "=================="
php artisan cache:clear 2>/dev/null && echo "✅ Cache cleared"
php artisan config:cache 2>/dev/null && echo "✅ Config cached"

# Clean bootstrap cache
echo "Cleaning bootstrap cache..."
rm -f bootstrap/cache/*.php 2>/dev/null && echo "✅ Bootstrap cache cleaned"

# Check disk again
echo ""
echo "4️⃣  DISK SPACE AFTER CLEANUP"
echo "============================="
df -h | grep -E "^/|Filesystem"
echo ""

# Test MySQL
echo "5️⃣  TESTING MYSQL CONNECTION"
echo "============================="
mysql -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;" 2>&1
if [ $? -eq 0 ]; then
    echo "✅ MySQL Connection OK"
else
    echo "❌ MySQL Connection FAILED"
    echo "   Checking MySQL service..."
    sudo systemctl status mysql 2>/dev/null || echo "   MySQL status check failed"
    echo "   Try: sudo systemctl start mysql"
fi

# Test .env
echo ""
echo "6️⃣  CHECKING CONFIGURATION"
echo "==========================="
if [ -f ".env" ]; then
    echo "✅ .env file exists"
    grep "DB_HOST\|DB_DATABASE\|DB_USERNAME" .env
else
    echo "❌ .env file NOT found!"
fi

# Final test
echo ""
echo "7️⃣  FINAL TEST"
echo "=============="
php artisan db:show 2>&1 | head -20

echo ""
echo "=========================================="
echo "✅ Diagnostic complete!"
echo ""
echo "📝 If MySQL still fails:"
echo "  1. Check MySQL is running: sudo systemctl status mysql"
echo "  2. Restart MySQL: sudo systemctl restart mysql"
echo "  3. Verify credentials in .env"
echo "  4. Check /var/log/mysql/error.log for errors"
