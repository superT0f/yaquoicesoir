# yaquoicesoir

French tv website to answer this question : yaquoicesoir ?
## screenshots

### Mobile
![mobile](screenshots/Screenshot-2025-09-30-mobile.png)

### Desktop

![desktop](screenshots/Screenshot-2025-09-30-desktop.png)

### Filter option
![filter](screenshots/Screenshot-2025-09-30-filter.png)

## Getting started

Make help for details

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
├── frontend
│   ├── index.html
│   ├── package.json
│   ├── package-lock.json
│   ├── public
│   │   └── assets
│   │       ├── channels
│   │       │   ├── arte.png
│   │       │   ├── canalplus.png
│   │       │   ├── france2.png
│   │       │   ├── france3.png
│   │       │   ├── france4.png
│   │       │   ├── m6.png
│   │       │   ├── placeholder.png
│   │       │   ├── tf1.png
│   │       │   └── tmc.png
│   │       └── placeholders
│   │           └── default.jpg
│   ├── src
│   │   ├── App.vue
│   │   ├── components
│   │   │   ├── ChannelFilter.vue
│   │   │   ├── DesktopHeader.vue
│   │   │   ├── DesktopProgramView.vue
│   │   │   ├── Footer.vue
│   │   │   ├── LoadingState.vue
│   │   │   ├── MobileFiltersOverlay.vue
│   │   │   ├── MobileHeader.vue
│   │   │   ├── MobileProgramView.vue
│   │   │   ├── NoProgram.vue
│   │   │   ├── ProgramCard.vue
│   │   │   └── TableView.vue
│   │   ├── composables
│   │   │   ├── useProgrammes.js
│   │   │   └── useSwipe.js
│   │   ├── main.js
│   │   └── utils
│   │       ├── channelUtils.js
│   │       ├── dateUtils.js
│   │       ├── deviceUtils.js
│   │       ├── imageUtils.js
│   │       └── primeTimeUtils.js
│   └── vite.config.js
├── LICENSE
├── Makefile
├── production # mount point to production folder @see Makefile:mount
├── README.md
└── scripts
    └── xml_to_sql.py
```


## License
GPL V3, @see [LICENSE](./LICENSE)

## Project status
POC

