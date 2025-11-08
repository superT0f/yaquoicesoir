#!/bin/bash
# 🔒 Lock .env file to prevent corruption

echo "🔒 Locking .env file to prevent corruption"
echo "=========================================="
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

cd "$PROD_API_PATH" || exit 1

echo "1️⃣  Creating immutable .env..."

# Make immutable
sudo chattr +i .env 2>/dev/null && echo "✅ .env is now immutable (locked)" || echo "⚠️  Could not lock (needs root or chattr)"

echo ""
echo "2️⃣  Checking status..."
lsattr .env 2>/dev/null || echo "   (chattr not available)"

echo ""
echo "3️⃣  If you need to edit .env in future:"
echo "   sudo chattr -i .env    (unlock)"
echo "   nano .env              (edit)"
echo "   sudo chattr +i .env    (lock again)"

echo ""
echo "✅ DONE - .env is protected!"
