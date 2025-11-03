# Development Guide

## Quick Start

### Running the Full Stack Locally

The application consists of:
- **Backend**: Laravel API (port 8000)
- **Frontend**: Flutter Web (port 8080)

#### Option 1: Using Make Commands (Recommended)

1. **Start Backend** (in terminal 1):
```bash
make dev-backend
```

2. **Start Frontend** (in terminal 2):
```bash
make dev-web
```

3. **Open your browser** at http://localhost:8080

#### Option 2: Manual Commands

1. **Backend**:
```bash
cd backend
php artisan serve --host=0.0.0.0 --port=8000
```

2. **Frontend**:
```bash
cd frontend
flutter build web --release
cd build/web
python3 -m http.server 8080
```

## Configuration

### Development vs Production

The Flutter app automatically detects the environment:

- **Development** (kDebugMode): Uses `http://localhost:8000` for API calls
- **Production** (Release build): Uses `https://yaquoicesoir.prigent.site`

This is configured in `frontend/lib/config/config.dart`:

```dart
static String get baseUrl => kDebugMode 
  ? 'http://localhost:8000'
  : 'https://yaquoicesoir.prigent.site';
```

## API Endpoints

### Base URL
- Development: `http://localhost:8000/api`
- Production: `https://yaquoicesoir.prigent.site/api`

### Available Endpoints

- `GET /api` - API info
- `GET /api/programmes?date=YYYY-MM-DD` - Get programmes for a specific date

Example:
```bash
curl "http://localhost:8000/api/programmes?date=2025-11-02"
```

## Common Issues

### Blank Page on http://localhost:8080

**Problem**: The page loads but shows blank/white screen

**Solutions**:
1. Make sure the backend is running on port 8000
2. Check browser console for API errors (F12)
3. Verify the Flutter build completed successfully
4. Clear browser cache and reload

### Port Already in Use

**Problem**: Port 8080 or 8000 is already in use

**Solution**:
```bash
# Kill process on port 8080
lsof -ti:8080 | xargs kill -9

# Kill process on port 8000
lsof -ti:8000 | xargs kill -9
```

### CORS Errors

**Problem**: Browser shows CORS policy errors

**Solution**: The Laravel backend should handle CORS properly. If not, check:
```bash
cd backend
php artisan config:clear
php artisan cache:clear
```

## Useful Commands

### Backend (Laravel)

```bash
# Artisan menu (interactive)
make menu

# Import XML TV data
php artisan import:xmltv

# Import SQL data
php artisan import:sql

# Import programme images
php artisan import:images

# Generate SQL dump for production
php artisan export:sql
```

### Frontend (Flutter)

```bash
# Build for web
cd frontend
flutter build web --release

# Build for Linux
flutter build linux --release

# Build APK for Android
flutter build apk --release
```

### Deployment

```bash
# Deploy everything to production
make deploy

# Just build and push frontend
make flutter-build-web push
```

## Development Workflow

1. **Make changes** to backend or frontend code
2. **Test locally**:
   - Backend: Changes apply immediately (unless config/cache changed)
   - Frontend: Rebuild with `flutter build web --release`
3. **Deploy to production**: `make deploy`
4. **Import data** (if needed): Use Artisan menu or `make sync-via-adminer`

## Architecture

```
yaquoicesoir/
├── backend/          # Laravel API
│   ├── app/
│   │   ├── Console/Commands/  # Artisan commands
│   │   ├── Http/Controllers/  # API controllers
│   │   ├── Models/           # Eloquent models
│   │   └── Services/         # Business logic
│   ├── database/
│   └── routes/api.php        # API routes
│
├── frontend/         # Flutter Web App
│   ├── lib/
│   │   ├── config/          # App configuration
│   │   ├── models/          # Data models
│   │   ├── screens/         # UI screens
│   │   ├── services/        # API services
│   │   └── widgets/         # Reusable components
│   └── build/web/           # Built web assets
│
└── production/       # Deployed files (mounted to Gandi)
    ├── api/         # Laravel backend
    └── *.html       # Flutter web frontend
```
