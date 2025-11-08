# 🔍 Backoffice Debug Guide

Si `/backoffice` retourne 404 ou page vierge, utilisez ces scripts.

## Quick Fixes

### 1. Fix Routes (le plus courant)
```bash
bash fix-backoffice-routes.sh
```

**Fait:**
- Vérifie routes/web.php
- Vide les caches
- Recache les routes
- Redémarre PHP-FPM

### 2. Full Debug
```bash
bash debug-backoffice.sh
```

**Affiche:**
- État des fichiers
- Routes configurées
- Cache status
- Logs d'erreur

### 3. Deploy Complet
```bash
bash deploy-backoffice.sh
```

**Fait tout:** verification + cache + restart

## Problèmes courants & solutions

### ❌ 404 Not Found

**Cause:** Routes non recachées

**Fix:**
```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api
php artisan route:cache
sudo systemctl restart php-fpm
```

### ❌ Page blanche

**Cause:** Erreur Laravel

**Fix:**
```bash
tail -50 storage/logs/laravel.log
```

Cherchez `error` ou `exception`

### ❌ 500 Internal Server Error

**Cause:** Permissions ou fichiers manquants

**Vérifier:**
```bash
ls -la app/Http/Controllers/BackofficeController.php
ls -la resources/views/backoffice/index.blade.php
grep backoffice routes/web.php
```

### ❌ Fichiers non trouvés

**Cause:** Pas copiés depuis ./production/

**Fix:**
```bash
# Sur votre machine
make push-backoffice

# Puis copier vers prod
rsync -avz production/ user@server:/path/
```

## Manual Steps

Si les scripts ne fonctionnent pas:

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# 1. Vérifier les fichiers
ls -la app/Http/Controllers/BackofficeController.php
ls -la resources/views/backoffice/index.blade.php

# 2. Vérifier les routes
grep -A 3 "backoffice" routes/web.php

# 3. Vider les caches
php artisan cache:clear
php artisan config:clear
php artisan view:clear

# 4. Recacher
php artisan config:cache
php artisan route:cache

# 5. Redémarrer
sudo systemctl restart php-fpm

# 6. Tester
curl https://yaquoicesoir.prigent.site/backoffice | head -20
```

## Vérifications avancées

### Routes enregistrées?
```bash
php artisan route:list | grep backoffice
```

### Controller existe?
```bash
php artisan tinker
>>> class_exists('App\Http\Controllers\BackofficeController')
>>> exit
```

### Vues compilées?
```bash
ls -la bootstrap/cache/
```

### Laravel fonctionne?
```bash
php artisan --version
php artisan db:show
```

## Logs à vérifier

```bash
# Laravel log
tail -f storage/logs/laravel.log

# Apache log
tail -f /var/log/apache2/error.log

# PHP-FPM log
tail -f /var/log/php-fpm.log
```

## Checklist après fix

- [ ] Routes dans web.php ✓
- [ ] BackofficeController.php existe ✓
- [ ] index.blade.php existe ✓
- [ ] Caches vidés ✓
- [ ] Routes recachées ✓
- [ ] PHP-FPM redémarré ✓
- [ ] https://yaquoicesoir.prigent.site/backoffice accessible ✓

## En dernier recours

```bash
# Tout vider et recommencer
php artisan cache:forget
php artisan cache:clear
php artisan config:clear
php artisan view:clear
rm -rf bootstrap/cache/*
php artisan config:cache
php artisan route:cache
sudo systemctl restart php-fpm
```

## Support

Documentation: 
- `README.md` - Scripts disponibles
- `BACKOFFICE.md` - Guide backoffice
- `DEPLOY_BACKOFFICE.md` - Déploiement
