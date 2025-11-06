#!/bin/bash
# Quick Test - Production DB Access

DB_HOST="localhost"
DB_USER="yaquoicesoir"
DB_PASS="REDACTED_TVDB_PASSWORD"
DB_NAME="yaquoicesoir"

echo "🔍 Testing Production Database Access"
echo "======================================"
echo ""

# Test 1: Can we reach MySQL?
echo "1️⃣  Testing MySQL Connection (localhost)..."
mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" -e "SELECT 1 as connection_ok;" 2>&1

if [ $? -eq 0 ]; then
    echo "✅ MySQL accessible via localhost"
else
    echo "❌ MySQL NOT accessible"
    echo "   Troubleshoot:"
    echo "   - Is MySQL running? sudo systemctl status mysql"
    echo "   - Try login as root: mysql -h localhost -u root -p"
    exit 1
fi

echo ""
echo "2️⃣  Checking Database..."
mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" -e "USE $DB_NAME; SELECT 1 as db_ok;" 2>&1

if [ $? -eq 0 ]; then
    echo "✅ Database '$DB_NAME' accessible"
else
    echo "❌ Database NOT accessible"
    exit 1
fi

echo ""
echo "3️⃣  Checking Tables..."
mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "SHOW TABLES;" 2>&1 | head -20

echo ""
echo "4️⃣  Sample Data..."
mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASS" "$DB_NAME" -e "
  SELECT 'Channels' as table_name, COUNT(*) as count FROM channels
  UNION ALL
  SELECT 'Programmes', COUNT(*) FROM programmes
  UNION ALL
  SELECT 'Prime Time Programs', COUNT(*) FROM programmes WHERE prime_time_slot = 1;
" 2>&1

echo ""
echo "✅ All tests completed!"
echo ""
echo "Next: Update production/backend/.env with these credentials"
echo "Then run: cd production/backend && php artisan migrate --force"
