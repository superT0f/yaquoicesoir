# yaquoicesoir

French tv website to answer this question : yaquoicesoir ?

## 🎬 Démo Interactive

[![asciicast](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH.svg)](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH)

**[▶️ Voir la démo interactive du menu artisan](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH)**

![Menu Artisan Demo](./artisan-menu-demo.gif)

## Screenshots

![android](./screenshots/2025-10-07-android.png)

![linux](./screenshots/2025-10-07-program-detail.png)

## Getting started

### 🚀 Quick Start

```bash
# Menu interactif (recommandé)
make menu
# ou
cd backend && php artisan app:interactive-menu

# Aide Makefile
make help
```

### 📺 Menu Interactif

La commande `make menu` lance une interface interactive complète avec :

- 📊 Dashboard avec statistiques en temps réel
- 📥 Import & synchronisation (XMLTV, SQL, images)
- 📤 Export & déploiement (SQL, production, Adminer)
- 🔧 Maintenance & nettoyage (cache, optimisation)
- 📊 Statistiques détaillées par chaîne
- 💻 Outils développement (Tinker, routes, tests)

Plus d'infos : [Backend README](./backend/README.md) | [Development Guide](./DEVELOPMENT.md)

## Structure du projet

```
.
├── backend/           # Laravel API
│   ├── app/          # Application code
│   ├── database/     # Migrations & seeders
│   ├── routes/       # API routes
│   └── public/       # Entry point
├── frontend/          # Flutter app
│   ├── lib/          # Dart code
│   └── assets/       # Images & resources
├── data/              # XMLTV source files
├── scripts/           # Import & processing scripts
│   └── xml_to_sql.py
├── production/        # Production mount point
├── Makefile           # Build & deploy commands
└── README.md          # This file
```

## Documentation

- 📱 **[Frontend (Flutter)](./frontend/README.md)** - Application mobile/web/desktop
- 🔧 **[Backend (Laravel)](./backend/README.md)** - API REST et documentation
- 💻 **[Development Guide](./DEVELOPMENT.md)** - Guide de développement
- 🎬 **[Demo & Screenshots](./DEMO.md)** - Démonstrations et captures

## License
GPL V3, @see [LICENSE](./LICENSE)

## Project status
POC
