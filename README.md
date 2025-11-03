# yaquoicesoir

French tv website to answer this question : yaquoicesoir ?
## screenshots

![android](./screenshots/2025-10-07-android.png)


![linux](./screenshots/2025-10-07-program-detail.png)



## Getting started

### 🚀 Quick Start

```bash
# Menu interactif (recommandé)
php artisan menu
# ou
./menu.sh

# Aide Makefile
make help
```

### 📺 Menu Interactif

La commande `php artisan menu` lance une interface interactive complète avec :

- 📊 Dashboard avec statistiques en temps réel
- 📥 Import & synchronisation (XMLTV, SQL, images)
- 📤 Export & déploiement (SQL, production, Adminer)
- 🔧 Maintenance & nettoyage (cache, optimisation)
- 📊 Statistiques détaillées par chaîne
- 💻 Outils développement (Tinker, routes, tests)

![Menu Artisan Demo](./artisan-menu-demo.gif)

Plus d'infos : [MENU_COMMAND.md](./backend/MENU_COMMAND.md)

#### 🎬 Enregistrement Asciinema

[![asciicast](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH.svg)](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH)

**[▶️ Voir la démo interactive complète](https://asciinema.org/a/ByRAWPI3dpoKRYz7cXhGeLbfH)**

Pour voir localement :
```bash
asciinema play artisan-menu-demo.cast
```

## main files

```
.
├── backend
│   ├── api
│   │   └── programmes.php
│   ├── config
│   │   └── db.php
│   └── sql
│       ├── create_user.template.sql
│       ├── import_data.sql
│       ├── schema.sql
│       └── view.sql
├── data
│   └── xmltv_fr.xml
├── digest.txt
├── frontend    # flutter       @see ./frontend/README
├── production  # mount point   @see Makefile:mount
├── LICENSE
├── Makefile
├── README.md   # its me !
└── scripts
    └── xml_to_sql.py
```

more doc on frontend par [here](./frontend/README.md)

## License
GPL V3, @see [LICENSE](./LICENSE)

## Project status
POC

