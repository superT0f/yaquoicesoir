---
layout: default
title: Home
---

# YaQuoiCeSoir 📺

> Guide TV intelligent et moderne pour les programmes prime time français

![Version](https://img.shields.io/badge/version-2.0.1-blue.svg)
![License](https://img.shields.io/badge/license-GPL%20V3-green.svg)
![Status](https://img.shields.io/badge/status-POC-orange.svg)

## 🎬 Démo Interactive

[![asciicast](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH.svg)](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH)

**[▶️ Voir la démo interactive du menu artisan](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH)**

![Menu Demo](./artisan-menu-demo.gif)

## 🚀 Quick Start

```bash
# Menu interactif (recommandé)
make menu

# Aide Makefile
make help
```

## 📱 Screenshots

<div style="display: flex; gap: 20px; flex-wrap: wrap;">
  <img src="./screenshots/2025-10-07-android.png" alt="Android" width="45%" />
  <img src="./screenshots/2025-10-07-program-detail.png" alt="Linux" width="45%" />
</div>

## ✨ Fonctionnalités

### Menu Interactif

- 📊 Dashboard avec statistiques en temps réel
- 📥 Import & synchronisation (XMLTV, SQL, images)
- 📤 Export & déploiement (SQL, production, Adminer)
- 🔧 Maintenance & nettoyage (cache, optimisation)
- 📊 Statistiques détaillées par chaîne
- 💻 Outils développement (Tinker, routes, tests)

## 🏗️ Architecture

```
├── backend/    # Laravel API (REST)
├── frontend/   # Flutter (mobile/web/desktop)
├── data/       # XMLTV source files
├── scripts/    # Import & processing
└── Makefile    # Build commands
```

## 📚 Documentation

- 📱 [Frontend (Flutter)](./frontend/README.md)
- 🔧 [Backend (Laravel)](./backend/README.md)
- 💻 [Development Guide](./DEVELOPMENT.md)
- 🎬 [Demo & Screenshots](./DEMO.md)

## 🔗 Liens

- 🌐 [Site en production](https://yaquoicesoir.prigent.site)
- 🦊 [GitLab Repository](https://gitlab.com/SuperT0f/yaquoicesoir)
- 📺 [Démo Asciinema](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH)

## 📄 License

GPL V3 - voir [LICENSE](./LICENSE)

---

**Status**: POC - Proof of Concept
