# Guide de Déploiement Production

Ce guide explique comment déployer YaQuoiCeSoir en production sur un serveur web Apache/Nginx.

## 🏗️ Architecture Production

```
production/
├── index.html              # Frontend Flutter (racine web)
├── assets/                 # Assets Flutter
├── flutter.js             
├── main.dart.js           
└── api/                    # Backend Laravel
    ├── app/
    ├── bootstrap/
    ├── config/
    ├── database/
    ├── public/             # Point d'entrée Laravel
    │   ├── index.php      # ⚠️ Ce fichier gère l'API
    │   ├── .htaccess
    │   └── images/
    ├── routes/
    ├── storage/            # ⚠️ Doit être writable
    ├── vendor/             # ⚠️ Dépendances PHP
    └── .env               # ⚠️ Configuration production
```

## 📋 Prérequis Serveur

### Logiciels Requis
- PHP 8.2+
- Composer
- MySQL/MariaDB
- Apache ou Nginx
- Extensions PHP:
  - `php-mysql`
  - `php-xml`
  - `php-mbstring`
  - `php-curl`
  - `php-gd`
  - `php-zip`

### Configuration Apache

Le serveur doit pointer vers `production/api/public/` pour l'API:

```apache
# /etc/apache2/sites-available/yaquoicesoir.conf

<VirtualHost *:80>
    ServerName yaquoicesoir.prigent.site
    DocumentRoot /vhosts/yaquoicesoir.prigent.site/htdocs
    
    # Frontend Flutter (racine)
    <Directory /vhosts/yaquoicesoir.prigent.site/htdocs>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    # Backend Laravel API
    Alias /api /vhosts/yaquoicesoir.prigent.site/htdocs/api/public
    <Directory /vhosts/yaquoicesoir.prigent.site/htdocs/api/public>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
        
        # Laravel routing
        <IfModule mod_rewrite.c>
            RewriteEngine On
            RewriteCond %{REQUEST_FILENAME} !-f
            RewriteCond %{REQUEST_FILENAME} !-d
            RewriteRule ^ index.php [L]
        </IfModule>
    </Directory>
    
    # Permissions storage
    <Directory /vhosts/yaquoicesoir.prigent.site/htdocs/api/storage>
        Options -Indexes
        Require all denied
    </Directory>
    
    ErrorLog ${APACHE_LOG_DIR}/yaquoicesoir_error.log
    CustomLog ${APACHE_LOG_DIR}/yaquoicesoir_access.log combined
</VirtualHost>
```

### Configuration Nginx

```nginx
server {
    listen 80;
    server_name yaquoicesoir.prigent.site;
    root /vhosts/yaquoicesoir.prigent.site/htdocs;
    
    index index.html;
    
    # Frontend Flutter (racine)
    location / {
        try_files $uri $uri/ /index.html;
    }
    
    # Backend Laravel API
    location /api {
        alias /vhosts/yaquoicesoir.prigent.site/htdocs/api/public;
        try_files $uri $uri/ @api;
        
        location ~ \.php$ {
            fastcgi_pass unix:/var/run/php/php8.2-fpm.sock;
            fastcgi_index index.php;
            include fastcgi_params;
            fastcgi_param SCRIPT_FILENAME $request_filename;
        }
    }
    
    location @api {
        rewrite /api/(.*)$ /api/index.php?/$1 last;
    }
    
    # Bloquer accès à storage
    location ~ /api/storage {
        deny all;
    }
}
```

## 🚀 Processus de Déploiement

### 1. Préparer l'Environnement Local

```bash
# Monter le répertoire de production via SSHFS
make mount

# Variables requises:
export G_LOGIN="votre_login"
export G_HOST="ssh.gandi.net"
export G_PASSWD="votre_mot_de_passe"
```

### 2. Build & Deploy

```bash
# Build complet et déploiement
make deploy
```

Cette commande effectue:
1. ✅ Build Flutter (frontend)
2. ✅ Build Laravel (backend)
   - `composer install --no-dev --optimize-autoloader`
   - `php artisan config:cache`
   - `php artisan route:cache`
   - `php artisan view:cache`
3. ✅ Sync frontend vers `production/`
4. ✅ Sync backend vers `production/api/`
5. ✅ Copie `.env.production` → `production/api/.env`

### 3. Configuration Post-Déploiement

**Sur le serveur de production**, exécuter:

```bash
# Aller dans le répertoire API
cd /vhosts/yaquoicesoir.prigent.site/htdocs/api

# Permissions storage et cache (important!)
chmod -R 775 storage bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache

# Vérifier le .env
cat .env

# Si vendor/ manque (première fois)
composer install --no-dev --optimize-autoloader

# Régénérer les caches optimisés
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Tester la configuration
php artisan about
```

### 4. Import des Données

```bash
# Local: Export et upload vers production
make sync-via-adminer

# Puis ouvrir dans le navigateur:
# https://yaquoicesoir.prigent.site/_adminer/adminer-5.4.1.php?username=yaquoicesoir&db=yaquoicesoir&import=
# Cliquer "Execute"
```

### 5. Vérification

```bash
# Tester l'API
curl https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-01

# Vérifier les logs
tail -f /vhosts/yaquoicesoir.prigent.site/htdocs/api/storage/logs/laravel.log
```

## 🔧 Workflows Courants

### Déploiement Rapide (code seulement)

```bash
# Sans rebuild complet
make push
```

### Mise à jour des données TV

```bash
# Local: Import et export
make tv-update
make sync-via-adminer

# Import via Adminer (navigateur)
```

### Mise à jour du code uniquement

```bash
# Build optimisé
make laravel-build

# Sync backend
cd backend
rsync -avz --no-owner --no-group \
  --exclude 'storage/logs/*' \
  --exclude '.env' \
  . /path/to/production/api/

# Sur serveur: Recache
cd /vhosts/.../htdocs/api
php artisan config:cache
php artisan route:cache
```

### Rollback

```bash
# Restaurer version précédente
cd /vhosts/yaquoicesoir.prigent.site
git checkout PREVIOUS_COMMIT

# Ou restaurer backup
cp -r /vhosts/backups/api-backup/ ./htdocs/api/
```

## ⚠️ Points d'Attention

### Permissions Critiques

```bash
# Ces dossiers DOIVENT être writables par le serveur web
storage/
storage/app/
storage/framework/
storage/framework/cache/
storage/framework/sessions/
storage/framework/views/
storage/logs/
bootstrap/cache/
```

### Fichiers Sensibles

```bash
# NE JAMAIS commiter dans git:
.env
vendor/
storage/logs/*.log
bootstrap/cache/*.php
storage/framework/cache/*
storage/framework/sessions/*
```

### Variables d'Environnement

Le fichier `.env.production` doit contenir:

```env
APP_ENV=production
APP_DEBUG=false
APP_URL=https://yaquoicesoir.prigent.site

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=yaquoicesoir
DB_USERNAME=yaquoicesoir
DB_PASSWORD=***

PRODUCTION_PATH=../production
ADMINER_URL="https://yaquoicesoir.prigent.site/_adminer/adminer-5.4.1.php?username=yaquoicesoir&db=yaquoicesoir&import="
```

### Optimisations Production

```bash
# Après chaque déploiement:
php artisan config:cache    # Cache config
php artisan route:cache     # Cache routes
php artisan view:cache      # Précompile views

# Si problème de cache:
php artisan cache:clear
php artisan config:clear
php artisan route:clear
php artisan view:clear
```

## 🐛 Troubleshooting

### Erreur 500

```bash
# Vérifier les logs
tail -100 storage/logs/laravel.log

# Vérifier les permissions
ls -la storage/
ls -la bootstrap/cache/

# Régénérer les caches
php artisan cache:clear
php artisan config:cache
```

### API ne répond pas

```bash
# Vérifier le point d'entrée
cat public/index.php

# Vérifier .htaccess
cat public/.htaccess

# Tester PHP
php -v
php artisan about
```

### Base de données

```bash
# Tester la connexion
php artisan db:show

# Vérifier les migrations
php artisan migrate:status
```

## 📊 Monitoring

### Logs à surveiller

```bash
# Logs Laravel
tail -f storage/logs/laravel.log

# Logs Apache
tail -f /var/log/apache2/yaquoicesoir_error.log

# Logs système
journalctl -u apache2 -f
```

### Performance

```bash
# Vérifier le cache Opcache
php -i | grep opcache

# Monitorer les requêtes
php artisan telescope  # Si installé
```

## 🔐 Sécurité

- ✅ `.env` non accessible via web
- ✅ `storage/` non accessible via web
- ✅ HTTPS activé (Let's Encrypt)
- ✅ `APP_DEBUG=false` en production
- ✅ Permissions correctes (775 pour storage, 755 pour le reste)
- ✅ Backup régulier de la base de données

## 📚 Ressources

- [Laravel Deployment](https://laravel.com/docs/12.x/deployment)
- [Laravel Optimization](https://laravel.com/docs/12.x/optimization)
- [Apache mod_rewrite](https://httpd.apache.org/docs/current/mod/mod_rewrite.html)
- [Nginx + Laravel](https://laravel.com/docs/12.x/deployment#nginx)
