#!/bin/bash
# Monitor and auto-clean .env corruption

echo "📡 Starting .env Monitor (Ctrl+C to stop)"
echo "========================================"
echo ""

PROD_API_PATH="/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api"

cd "$PROD_API_PATH" || exit 1

LAST_SIZE=0
CLEAN_COUNT=0

while true; do
    SIZE=$(wc -c < .env 2>/dev/null)
    
    # If file grew unexpectedly, it's being corrupted
    if [ "$SIZE" -gt "$LAST_SIZE" ] && [ "$LAST_SIZE" -gt 0 ]; then
        GROWTH=$((SIZE - LAST_SIZE))
        if [ "$GROWTH" -gt 100 ]; then
            echo "[$(date '+%H:%M:%S')] ⚠️  .env grew by $GROWTH bytes - CLEANING!"
            
            # Remove corruption
            sed -i '/<current_datetime>/d' .env
            sed -i '/<\/current_datetime>/d' .env
            sed -i '/<[^>]*>/d' .env
            
            CLEAN_COUNT=$((CLEAN_COUNT + 1))
            echo "[$(date '+%H:%M:%S')] ✅ Cleaned (count: $CLEAN_COUNT)"
            
            # Recache
            php artisan config:clear 2>&1 > /dev/null
            php artisan config:cache 2>&1 > /dev/null
        fi
    fi
    
    LAST_SIZE=$SIZE
    
    # Check every 5 seconds
    sleep 5
done
