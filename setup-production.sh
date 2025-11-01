#!/bin/bash

# Production Setup Script for YaQuoiCeSoir
# This script helps you configure production database sync

set -e

YELLOW='\033[1;33m'
GREEN='\033[1;32m'
RED='\033[1;31m'
BLUE='\033[1;34m'
NC='\033[0m'

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         Production Database Setup - YaQuoiCeSoir                ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Check if we're in the right directory
if [ ! -f "backend/artisan" ]; then
    echo -e "${RED}❌ Error: Please run this script from the project root directory${NC}"
    exit 1
fi

cd backend

# Check if .env.production exists
if [ -f ".env.production" ]; then
    echo -e "${YELLOW}⚠️  .env.production already exists${NC}"
    read -p "Do you want to reconfigure it? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${BLUE}Using existing configuration${NC}"
        SKIP_CONFIG=1
    fi
fi

if [ -z "$SKIP_CONFIG" ]; then
    echo -e "${BLUE}📝 Please enter your production database credentials:${NC}"
    echo ""

    read -p "Database Host (default: 127.0.0.1): " DB_HOST
    DB_HOST=${DB_HOST:-127.0.0.1}

    read -p "Database Port (default: 3306): " DB_PORT
    DB_PORT=${DB_PORT:-3306}

    read -p "Database Name: " DB_NAME
    if [ -z "$DB_NAME" ]; then
        echo -e "${RED}❌ Database name is required${NC}"
        exit 1
    fi

    read -p "Database Username: " DB_USER
    if [ -z "$DB_USER" ]; then
        echo -e "${RED}❌ Database username is required${NC}"
        exit 1
    fi

    read -sp "Database Password: " DB_PASS
    echo ""
    if [ -z "$DB_PASS" ]; then
        echo -e "${RED}❌ Database password is required${NC}"
        exit 1
    fi

    # Update .env.production
    echo -e "${YELLOW}📝 Updating .env.production...${NC}"
    
    sed -i "s|DB_HOST=.*|DB_HOST=$DB_HOST|g" .env.production
    sed -i "s|DB_PORT=.*|DB_PORT=$DB_PORT|g" .env.production
    sed -i "s|DB_DATABASE=.*|DB_DATABASE=$DB_NAME|g" .env.production
    sed -i "s|DB_USERNAME=.*|DB_USERNAME=$DB_USER|g" .env.production
    sed -i "s|DB_PASSWORD=.*|DB_PASSWORD=$DB_PASS|g" .env.production

    echo -e "${GREEN}✅ Configuration saved${NC}"
fi

echo ""
echo -e "${BLUE}🔌 Testing connection to production database...${NC}"

if php artisan sync:production --test; then
    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║              ✅ Setup Completed Successfully! ✅                 ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${BLUE}Next steps:${NC}"
    echo ""
    echo -e "1. Ensure production database has the correct schema:"
    echo -e "   ${YELLOW}ssh to production and run: php artisan migrate --force${NC}"
    echo ""
    echo -e "2. Sync your data to production:"
    echo -e "   ${YELLOW}cd backend && php artisan sync:production${NC}"
    echo -e "   ${YELLOW}or: make sync-production${NC}"
    echo ""
    echo -e "3. Read full documentation:"
    echo -e "   ${YELLOW}cat PRODUCTION_SETUP.md${NC}"
    echo ""
else
    echo ""
    echo -e "${RED}❌ Connection test failed!${NC}"
    echo ""
    echo -e "${YELLOW}Possible issues:${NC}"
    echo "  • Wrong credentials"
    echo "  • MySQL server not accessible"
    echo "  • Firewall blocking connection"
    echo "  • MySQL user doesn't have proper permissions"
    echo ""
    echo -e "${YELLOW}Try using SSH tunnel:${NC}"
    echo "  ssh -L 3307:localhost:3306 user@your-server"
    echo "  Then set DB_HOST=127.0.0.1 and DB_PORT=3307"
    echo ""
    exit 1
fi
