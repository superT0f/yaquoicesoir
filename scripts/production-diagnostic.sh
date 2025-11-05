#!/bin/bash
# Diagnostic script for YaQuoiCeSoir production deployment

echo "🔍 YaQuoiCeSoir Production Diagnostic"
echo "===================================="
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check MySQL
echo "1️⃣  Checking MySQL..."
if command -v mysql &> /dev/null; then
    echo -e "${GREEN}✓${NC} MySQL client installed"
    
    if sudo systemctl is-active --quiet mysql || sudo systemctl is-active --quiet mariadb; then
        echo -e "${GREEN}✓${NC} MySQL service is running"
    else
        echo -e "${RED}✗${NC} MySQL service is NOT running"
        echo "  → Run: sudo systemctl start mysql"
    fi
    
    # Test connection
    if mysql -h 127.0.0.1 -u yaquoicesoir -p${DB_PASSWORD} -e "SELECT 1;" &>/dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} MySQL connection successful"
    else
        echo -e "${RED}✗${NC} MySQL connection FAILED"
        echo "  → Check credentials in .env"
    fi
else
    echo -e "${RED}✗${NC} MySQL not installed"
    echo "  → Run: sudo apt install mysql-server"
fi

echo ""
echo "2️⃣  Checking PHP..."
if command -v php &> /dev/null; then
    PHP_VERSION=$(php -v | head -n 1)
    echo -e "${GREEN}✓${NC} PHP installed: ${PHP_VERSION}"
else
    echo -e "${RED}✗${NC} PHP not installed"
fi

echo ""
echo "3️⃣  Checking Laravel files..."
BACKEND_PATH="/home/yaquoicesoir/production/backend"

if [ -d "$BACKEND_PATH" ]; then
    echo -e "${GREEN}✓${NC} Backend directory exists"
    
    if [ -f "$BACKEND_PATH/.env" ]; then
        echo -e "${GREEN}✓${NC} .env file exists"
    else
        echo -e "${YELLOW}⚠${NC}  .env file missing - copy from .env.example"
    fi
    
    if [ -d "$BACKEND_PATH/storage" ]; then
        echo -e "${GREEN}✓${NC} Storage directory exists"
        STORAGE_OWNER=$(ls -ld "$BACKEND_PATH/storage" | awk '{print $3}')
        echo "  → Owner: $STORAGE_OWNER"
    fi
else
    echo -e "${RED}✗${NC} Backend directory not found"
    echo "  → Expected: $BACKEND_PATH"
fi

echo ""
echo "4️⃣  Checking Web Server..."
if command -v apache2 &> /dev/null; then
    if sudo systemctl is-active --quiet apache2; then
        echo -e "${GREEN}✓${NC} Apache is running"
    else
        echo -e "${YELLOW}⚠${NC}  Apache is installed but not running"
    fi
elif command -v nginx &> /dev/null; then
    if sudo systemctl is-active --quiet nginx; then
        echo -e "${GREEN}✓${NC} Nginx is running"
    else
        echo -e "${YELLOW}⚠${NC}  Nginx is installed but not running"
    fi
else
    echo -e "${RED}✗${NC} No web server (Apache/Nginx) found"
fi

echo ""
echo "5️⃣  Checking File Permissions..."
if [ -d "$BACKEND_PATH" ]; then
    STORAGE_PERMS=$(stat -c %a "$BACKEND_PATH/storage" 2>/dev/null)
    BOOTSTRAP_PERMS=$(stat -c %a "$BACKEND_PATH/bootstrap/cache" 2>/dev/null)
    echo "  → Storage: $STORAGE_PERMS (should be 775)"
    echo "  → Bootstrap: $BOOTSTRAP_PERMS (should be 775)"
fi

echo ""
echo "6️⃣  API Connectivity Test..."
RESPONSE=$(curl -s -w "%{http_code}" "https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-04")
HTTP_CODE="${RESPONSE: -3}"
if [ "$HTTP_CODE" == "200" ]; then
    echo -e "${GREEN}✓${NC} API responding (HTTP $HTTP_CODE)"
elif [ "$HTTP_CODE" == "000" ]; then
    echo -e "${RED}✗${NC} Cannot reach API"
else
    echo -e "${YELLOW}⚠${NC}  API responding with HTTP $HTTP_CODE"
fi

echo ""
echo "===================================="
echo "📋 Next Steps:"
echo "1. If MySQL is not running: sudo systemctl start mysql"
echo "2. Configure .env with correct database credentials"
echo "3. Import data: php artisan migrate"
echo "4. Test API: curl https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-04"
echo ""
