# yaquoicesoir 📺

French TV guide answering: **C'est quoi ce soir à la TV ?** 🎬

## 🎬 Interactive Demo - Artisan Menu

> The easiest way to manage your TV guide! Interactive menu for all operations.

<asciinema-player src="./artisan-menu-complete.cast" cols="140" rows="40" preload="true" autoplay="true"></asciinema-player>

**[View full demo on asciinema.org →](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH)**

---

## 🚀 Quick Start

### Interactive Menu (Recommended)

```bash
# Launch interactive menu
make menu
# or
cd backend && php artisan app:interactive-menu

# Get help
make help
```

### 📺 Interactive Menu Features

The `make menu` command launches a complete interactive interface with:

- 📊 **Dashboard** - Real-time statistics
- 📥 **Import & Sync** - XMLTV, SQL, images
- 📤 **Export & Deploy** - SQL, production, Adminer
- 🔧 **Maintenance** - Cache, optimization, cleanup
- 📊 **Channel Stats** - Detailed per-channel analysis
- 💻 **Dev Tools** - Tinker, routes, tests

---

## 📸 Screenshots

![android](./screenshots/2025-10-07-android.png)

![program-detail](./screenshots/2025-10-07-program-detail.png)

---

## 📂 Project Structure

```
.
├── backend/               # Laravel API
│   ├── app/              # Application code
│   ├── database/         # Migrations & seeders
│   ├── routes/           # API & web routes
│   ├── public/           # Entry point
│   └── README.md         # Backend documentation
├── frontend/              # Flutter app
│   ├── lib/              # Dart code
│   ├── assets/           # Images & resources
│   └── README.md         # Frontend documentation
├── data/                  # XMLTV source files
├── scripts/               # Import & processing
│   └── xml_to_sql.py     # XMLTV to database
├── production/            # Production mount point
├── channel_logos/         # TV channel logos
├── docs/                  # Documentation
├── Makefile               # Build & deploy commands
└── README.md              # This file
```

---

## 📚 Documentation

- **[Backend (Laravel)](./backend/README.md)** - API REST & full documentation
- **[Frontend (Flutter)](./frontend/README.md)** - Mobile/web/desktop app
- **[Development Guide](./DEVELOPMENT.md)** - Development setup & workflow
- **[Demo & Details](./DEMO.md)** - Screenshots & detailed features
- **[Database Config](./DB_CONFIG.md)** - Database setup guide
- **[Production Deployment](./PRODUCTION_SETUP.md)** - Production deployment
- **[Backoffice Deployment](./DEPLOY_BACKOFFICE.md)** - Backoffice setup

---

## 🔧 Development

### Setup

```bash
# Backend setup
cd backend
composer install
cp .env.example .env
php artisan key:generate

# Frontend setup (optional)
cd frontend
flutter pub get
```

### Database

See [DB_CONFIG.md](./DB_CONFIG.md) for MySQL setup and migrations.

### Run Services

```bash
# Backend API server
cd backend
php artisan serve

# Frontend dev server (if using web)
cd frontend
flutter web
```

---

## 📦 Deployment

### Production

```bash
# See production docs
make push

# OR use interactive menu
make menu
```

### GitLab Pages

Documentation site is auto-deployed via GitLab CI/CD. See `.gitlab-ci.yml`.

---

## 📋 Available Commands

```bash
make help              # Show all available commands
make menu              # Interactive menu
make tv-update         # Update TV data
make tv-import         # Import XMLTV data
make deploy            # Build and deploy all
make clean             # Clean build artifacts
make push-backoffice   # Deploy backoffice to production
make prod-deploy-backoffice  # Final deployment steps
```

---

## 🐛 Troubleshooting

### Database Connection Issues

- Check `DB_HOST` in `.env` - use `localhost` instead of `127.0.0.1` for socket connection
- Verify MySQL is running: `mysql -u root -p`
- See [PRODUCTION_MYSQL_FIX.md](./PRODUCTION_MYSQL_FIX.md)

### Cache Issues

```bash
cd backend
php artisan cache:clear
php artisan config:cache
```

### Image Download Failures

```bash
cd backend
php artisan tv:update
```

---

## 📝 License

GPL V3 - See [LICENSE](./LICENSE)

---

## 📊 Project Status

**POC** (Proof of Concept)

Current focus:
- ✅ Core TV program aggregation
- ✅ Interactive CLI menu
- ✅ Backend API
- ⚠️ Production backoffice UI
- 🚧 Enhanced image handling

---

## 🤝 Contributing

See [DEVELOPMENT.md](./DEVELOPMENT.md) for contribution guidelines.

