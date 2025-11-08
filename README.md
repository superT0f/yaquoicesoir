# yaquoicesoir 📺

French TV guide answering: **C'est quoi ce soir à la TV ?** 🎬

## 🎬 Interactive Demo

The easiest way to manage your TV guide! Interactive CLI menu for all operations:

<asciinema-player src="./artisan-menu-complete.cast" cols="140" rows="40" preload="true" autoplay="true"></asciinema-player>

**[View full demo on asciinema.org →](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH)**

---

## 🚀 Quick Start

### Interactive Menu (Recommended)

```bash
# Launch interactive menu
make menu

# Or directly
cd backend && php artisan app:interactive-menu
```

### 📺 Interactive Menu Features

The `make menu` command launches a complete interactive interface:

- 📊 **Dashboard** - Real-time statistics & database info
- 📥 **Import & Sync** - XMLTV data, SQL, program images
- 📤 **Export & Deploy** - Deployment to production
- 🔧 **Maintenance** - Cache management, optimization
- 📊 **Channel Analytics** - Detailed per-channel statistics
- 💻 **Dev Tools** - Artisan tinker, route listing, testing

---

## 📸 Screenshots

![Android App](./screenshots/2025-10-07-android.png)

![Program Detail](./screenshots/2025-10-07-program-detail.png)

---

## 📂 Project Structure

```
.
├── backend/               # Laravel API & Backoffice
│   ├── app/              # Application code
│   ├── database/         # Migrations & seeders
│   ├── routes/           # API & web routes
│   ├── public/           # Web entry point
│   ├── resources/views/  # Blade templates
│   └── README.md         # Backend documentation
├── frontend/              # Flutter mobile/web app
│   ├── lib/              # Dart application code
│   ├── assets/           # Images & resources
│   └── README.md         # Frontend documentation
├── production/            # Production deployment
│   ├── api/              # Production API (symlink)
│   ├── _adminer/         # Database browser
│   └── fixdb/            # Database repair scripts
├── docs/                  # Additional documentation
├── channel_logos/         # TV channel logos
├── screenshots/           # UI screenshots
├── Makefile               # Build & deploy commands
└── README.md              # This file
```

---

## 📚 Documentation

- **[Backend (Laravel)](./backend/README.md)** - API REST, backoffice UI
- **[Frontend (Flutter)](./frontend/README.md)** - Mobile & web app
- **[Development Guide](./DEVELOPMENT.md)** - Local setup & contribution
- **[Demo & Features](./DEMO.md)** - Detailed feature showcase

---

## 🔧 Development

### Requirements

- PHP 8.3+ with composer
- MySQL 8.0+
- Node.js 18+ (for frontend)
- Flutter 3.19+ (for mobile/web)

### Setup

```bash
# Backend setup
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate

# Frontend setup (optional)
cd frontend
flutter pub get
flutter run -d chrome  # web
flutter run -d device  # mobile
```

### Database Setup

```bash
# Create database
mysql -u root -p
CREATE DATABASE yaquoicesoir CHARACTER SET utf8mb4;

# Run migrations
cd backend
php artisan migrate --seed
```

### Run Locally

```bash
# Terminal 1: Backend API
cd backend
php artisan serve

# Terminal 2: Frontend (optional)
cd frontend
flutter web
```

API will be available at: `http://localhost:8000/api`

---

## 📦 Deployment

### Quick Deployment

```bash
# Using the interactive menu
make menu
# Then select "Export & Deploy" → "Deploy to Production"

# Or directly
make deploy
```

### GitLab Pages Documentation

Auto-deployed via GitLab CI/CD pipeline. See `.gitlab-ci.yml`.

To build locally:
```bash
gem install bundler jekyll
jekyll build -d public
```

---

## 📋 Available Commands

```bash
make help                  # Show all commands
make menu                  # Interactive CLI menu
make tv-update             # Update TV program data
make tv-import             # Import XMLTV data
make clean                 # Clean build artifacts
make deploy                # Full deployment
make push                  # Push to production
```

---

## 🐛 Troubleshooting

### Database Connection Issues

- **Connection refused**: Use `localhost` instead of `127.0.0.1` in `.env`
- **Access denied**: Check credentials in `.env`
- Verify MySQL: `mysql -u root -p -e "SELECT 1"`

### Cache Issues

```bash
cd backend
php artisan cache:clear
php artisan config:cache
php artisan route:cache
```

### Image Download Failures

```bash
# Manually trigger update
cd backend
php artisan tv:update

# Check logs
tail -50 storage/logs/laravel.log
```

### Build Issues

```bash
# Clean and rebuild
make clean
composer install
php artisan migrate:refresh --seed
```

---

## 🔐 Backoffice Access

**URL**: `/api/backoffice`

**Authentication**: Password-protected (set via `BACKOFFICE_PASSWORD` env var)

**Features**:
- Execute artisan commands
- Download program images
- Monitor database
- Clear caches
- View system statistics

---

## 📊 Project Status

**POC** (Proof of Concept) → **Alpha**

Current focus:
- ✅ Core TV program aggregation
- ✅ Interactive CLI menu
- ✅ Backend API (Laravel)
- ✅ Production backoffice UI
- ✅ Enhanced image handling
- 🚧 Mobile app refinements
- 🚧 Additional TV sources

---

## 🤝 Contributing

Contributions welcome! See [DEVELOPMENT.md](./DEVELOPMENT.md) for guidelines.

Process:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

---

## 📝 License

GPL V3 - See [LICENSE](./LICENSE) for details.

---

## 📧 Support

Found an issue? Please open an issue on GitLab with:
- Description of the problem
- Steps to reproduce
- Expected vs actual behavior
- Environment (OS, PHP version, MySQL version)

---

**Last updated**: November 2024
