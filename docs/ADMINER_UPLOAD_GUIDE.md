# Adminer Upload Guide - Production Sync

## 🎯 Quick Summary

Since SSH tunnel is difficult, use **Adminer UI** to upload the SQL file directly!

## ✅ What's Ready

- **File**: `production_sync.sql` (853 KB)
- **Location**: `/home/tof/project/yaquoicesoir/production_sync.sql`
- **Contains**: 457 channels + 1,864 programmes + schema

## 🌐 How to Upload via Adminer

### Step 1: Generate SQL File

```bash
make export-sql
```

This creates `production_sync.sql` in the project root.

### Step 2: Open Adminer

Open your Gandi production Adminer URL in a browser:
- Usually: `https://your-site.gpaas.net/adminer/`
- Login with your MySQL credentials

### Step 3: Select Database

- Click on your database name (usually `yaquoicesoir`)

### Step 4: Import SQL

1. Click **"Import"** in the left menu
2. Click **"Choose file"** button
3. Select `production_sync.sql` from your computer
4. Click **"Execute"**

### Step 5: Wait & Verify

- Import takes ~10-30 seconds
- Check for success message
- Verify data:
  - Click "channels" → Should see 457 rows
  - Click "programmes" → Should see 1,864 rows

## 📋 What Gets Imported

The SQL file contains:

```sql
-- Drop existing tables (safe)
DROP TABLE IF EXISTS `channels`;
DROP TABLE IF EXISTS `programmes`;

-- Create tables with schema
CREATE TABLE `channels` (...);
CREATE TABLE `programmes` (...);

-- Insert all channels (457 rows)
INSERT INTO `channels` ...

-- Clear and insert all programmes (1,864 rows)
TRUNCATE TABLE `programmes`;
INSERT INTO `programmes` ...
```

## ⚡ Makefile Commands

```bash
# Export SQL file
make export-sql

# Update local data, then export
make tv-import
make export-sql
```

## 🔄 Daily Workflow

```bash
# 1. Update local database
make tv-import

# 2. Export to SQL
make export-sql

# 3. Upload via Adminer
#    Open Adminer → Import → production_sync.sql → Execute

# 4. Verify in Adminer
#    Browse channels and programmes tables
```

## 📊 File Structure

```
production_sync.sql
├── Header (UTF-8, disable foreign key checks)
├── Schema
│   ├── DROP TABLE channels
│   ├── CREATE TABLE channels
│   ├── DROP TABLE programmes
│   └── CREATE TABLE programmes
├── Data
│   ├── INSERT channels (457 rows)
│   └── INSERT programmes (1,864 rows in batches of 100)
└── Footer (enable foreign key checks)
```

## ⚠️ Important Notes

- **Safe to run multiple times** - Uses DROP TABLE IF EXISTS
- **Replaces all data** - TRUNCATE programmes before insert
- **No manual schema creation needed** - Schema included in SQL
- **UTF-8 compatible** - Handles French characters properly
- **Batch inserts** - Programmes inserted in groups of 100 for efficiency

## 🔍 Troubleshooting

### "File too large"

Edit `php.ini` on production:
```ini
upload_max_filesize = 10M
post_max_size = 10M
```

Or split the file:
```bash
# Export schema only
cd backend
php artisan export:sql --schema-only ../schema.sql

# Export data only
php artisan export:sql --data-only ../data.sql
```

Then upload both files separately.

### "Timeout during import"

Increase PHP execution time in Adminer or split the import.

### "Foreign key constraint fails"

The SQL file already handles this with:
```sql
SET FOREIGN_KEY_CHECKS = 0;
-- ... imports ...
SET FOREIGN_KEY_CHECKS = 1;
```

Should not happen!

## 🎬 Alternative: Via SFTP

If Adminer has size limits:

```bash
# Mount production
make mount

# Copy SQL file
cp production_sync.sql production/

# SSH to production
ssh $G_LOGIN@$G_HOST

# Import via command line
mysql -u yaquoicesoir -p yaquoicesoir < production_sync.sql

# Unmount
make umount
```

## 📚 More Commands

| Command | Description |
|---------|-------------|
| `php artisan export:sql` | Export to default location |
| `php artisan export:sql myfile.sql` | Export to specific file |
| `php artisan export:sql --schema-only` | Export schema only |
| `php artisan export:sql --data-only` | Export data only |

## ✨ Benefits vs SSH Tunnel

- ✅ No SSH tunnel needed
- ✅ Works through web browser
- ✅ Visual progress indicator
- ✅ Easy to verify import success
- ✅ Can see errors immediately
- ✅ Works from any location

## 🚀 Ready!

Your SQL file is ready at:
```
/home/tof/project/yaquoicesoir/production_sync.sql
```

Just open Adminer and import it!
