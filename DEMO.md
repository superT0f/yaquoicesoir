# 🎬 Recording a Demo of the Artisan Menu

## Quick Start

### Option 1: Manual Recording (Recommended)

```bash
# Start recording
cd backend
asciinema rec demo-artisan-menu.cast

# In the recording:
php artisan menu

# Navigate through the menu:
# - Use arrow keys to explore categories
# - Press Enter to select options
# - Press Esc to go back
# - Press Ctrl+C to exit menu
# - Type 'exit' to stop recording

# Press Ctrl+D to stop recording
```

### Option 2: Using the Script

```bash
./record-demo.sh
# Then manually interact with the menu
# Press Ctrl+D when done
```

## What to Showcase

1. **Main Menu Display**
   - Beautiful ASCII art banner with YAQUOICESOIR
   - Version number and links
   - Statistics dashboard (channels, programs, database size)

2. **Navigate Categories**
   - 📥 Import & Synchronisation
   - 📤 Export & Déploiement
   - 🔧 Maintenance & Nettoyage
   - 📊 Statistiques détaillées
   - 💻 Outils développement

3. **Show Some Commands**
   - Select "Import & Synchronisation"
   - Show available import commands
   - Go back to main menu
   - Select "Statistics"
   - Show detailed statistics

4. **Exit Gracefully**
   - Press Esc to go back
   - Exit the menu

## Playback

```bash
# Play locally
asciinema play demo-artisan-menu.cast

# Play with custom speed
asciinema play -s 2 demo-artisan-menu.cast  # 2x speed
asciinema play -i 2 demo-artisan-menu.cast  # Max 2s idle time
```

## Upload & Share

```bash
# Upload to asciinema.org (public)
asciinema upload demo-artisan-menu.cast

# You'll get a URL to share, e.g.:
# https://asciinema.org/a/xxxxx
```

## Embed in Documentation

After uploading, you can embed it in your README or documentation:

### Markdown
```markdown
[![asciicast](https://asciinema.org/a/xxxxx.svg)](https://asciinema.org/a/xxxxx)
```

### HTML
```html
<script src="https://asciinema.org/a/xxxxx.js" id="asciicast-xxxxx" async></script>
```

## Tips

- **Keep it short**: 30-60 seconds is ideal
- **Show key features**: Focus on the most impressive parts
- **Smooth navigation**: Practice before recording
- **Use idle-time-limit**: Reduces wait time in playback
  ```bash
  asciinema rec --idle-time-limit 2 demo.cast
  ```
- **Terminal size**: Make sure your terminal is at least 80x24
  ```bash
  # Check current size
  tput cols; tput lines
  ```

## Advanced: Automated Demo with expect

If you want a fully automated demo, you can install `expect`:

```bash
sudo apt-get install expect
```

Then create an expect script to automate the navigation.

## Troubleshooting

### Recording not starting
```bash
# Check if asciinema is installed
which asciinema

# Install if needed
sudo apt-get install asciinema
```

### Menu not displaying correctly
```bash
# Make sure terminal supports Unicode
echo $LANG  # Should show UTF-8

# Set if needed
export LANG=en_US.UTF-8
```

### Colors not showing
```bash
# Make sure TERM is set correctly
echo $TERM  # Should be xterm-256color or similar

# Set if needed
export TERM=xterm-256color
```

## Example Recording Session

```bash
cd /home/tof/project/yaquoicesoir/backend

# Start recording with good settings
asciinema rec \
  --title "YaQuoiCeSoir - Menu Artisan" \
  --idle-time-limit 2 \
  --overwrite \
  demo-artisan-menu.cast

# In the recording:
php artisan menu

# 1. Wait 2 seconds to show main screen
# 2. Press Down Arrow twice
# 3. Press Enter
# 4. Wait 2 seconds
# 5. Press Esc
# 6. Press Down Arrow
# 7. Press Enter
# 8. Wait 2 seconds
# 9. Press Esc
# 10. Press Ctrl+C to exit menu
# 11. Press Ctrl+D to stop recording

# Upload
asciinema upload demo-artisan-menu.cast
```

Enjoy your demo! 🎉
