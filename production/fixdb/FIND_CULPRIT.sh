#!/bin/bash
# Find what's appending <current_datetime> to .env

echo "🔍 FINDING WHAT CORRUPTS .ENV"
echo "============================="
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

cd "$PROD_API_PATH" || exit 1

echo "1️⃣  Searching for redirection to .env..."
echo ""

# Search for dangerous commands
echo "Searching in shell files..."
find . -name "*.sh" -type f 2>/dev/null | while read f; do
    if grep -l '\.env' "$f" 2>/dev/null; then
        echo "   Found: $f"
        grep -n '\.env' "$f"
    fi
done

echo ""
echo "2️⃣  Searching in PHP files..."
find . -name "*.php" -type f 2>/dev/null | while read f; do
    if grep -l 'putenv\|_ENV\|setenv' "$f" 2>/dev/null | grep -v vendor | grep -v bootstrap; then
        echo "   Found: $f"
    fi
done

echo ""
echo "3️⃣  Checking for cron jobs..."
crontab -l 2>/dev/null | grep -v "^#" || echo "   (no cron found)"

echo ""
echo "4️⃣  Checking Apache/PHP logs..."
tail -20 /var/log/php-fpm.log 2>/dev/null | grep -i error | head -5 || echo "   (no recent errors)"

echo ""
echo "5️⃣  Checking recent file modifications..."
find . -name ".env*" -type f -newermt "10 minutes ago" 2>/dev/null | while read f; do
    echo "   Recently modified: $f"
    stat "$f" 2>/dev/null | grep Modify
done

echo ""
echo "SOLUTION:"
echo "========="
echo "The <current_datetime> is being appended by something in the API"
echo ""
echo "Most likely: A command with output redirection:"
echo "  command output > .env (wrong!)"
echo "  command output >> .env (still wrong!)"
echo ""
echo "Find and remove that redirection!"
