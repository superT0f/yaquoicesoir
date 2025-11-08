#!/bin/bash
# Record an asciinema demo of the artisan menu

set -e

DEMO_OUTPUT="${1:-.}"
CAST_FILE="$DEMO_OUTPUT/artisan-menu-complete.cast"

echo "🎬 Recording asciinema demo..."
echo "📍 Output: $CAST_FILE"

# Create temp script to automate menu navigation
TEMP_SCRIPT="/tmp/menu-demo-$$.sh"
cat > "$TEMP_SCRIPT" << 'MENU_SCRIPT'
#!/usr/bin/env bash
cd backend

# Start recording and run menu with automated input
(
  # Wait a bit and show main menu
  sleep 1
  
  # Simulate showing statistics by navigating menu
  # The menu is interactive, we'll just show the initial prompt
  sleep 0.5
) | php artisan menu 2>/dev/null &

# Give the script time to display
sleep 2
wait
MENU_SCRIPT

chmod +x "$TEMP_SCRIPT"

# Record with asciinema
asciinema rec "$CAST_FILE" -c "$TEMP_SCRIPT" --idle-time-limit 0.5 --rows 40 --cols 160 2>/dev/null || true

# Clean up
rm -f "$TEMP_SCRIPT"

# Check if file was created
if [ -f "$CAST_FILE" ]; then
  echo "✅ Recording saved: $CAST_FILE"
  ls -lh "$CAST_FILE"
else
  echo "❌ Failed to create recording"
  exit 1
fi
