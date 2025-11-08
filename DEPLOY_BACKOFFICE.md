# 🚀 Déploiement Backoffice en Production

## Prérequis

```bash
SSH vers: 4144916@console.dc2.gpaas.net
Password: hackthis42
```

## Étapes de déploiement

### 1️⃣ Pull les dernières modifications

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs
git pull origin main
```

### 2️⃣ Vérifier les fichiers

```bash
cd api

# Vérifier le controller
ls -la app/Http/Controllers/BackofficeController.php

# Vérifier la vue
ls -la resources/views/backoffice/index.blade.php

# Vérifier les routes
grep -A 5 "backoffice" routes/web.php
```

### 3️⃣ Composer install (si besoin)

```bash
composer install --no-dev --optimize-autoloader
```

### 4️⃣ Vider les caches Laravel

```bash
php artisan cache:clear
php artisan config:clear
php artisan view:clear
```

### 5️⃣ Recacher la configuration

```bash
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

### 6️⃣ Vérifier les permissions

```bash
chmod -R 755 .
chmod -R 775 storage/
chmod -R 775 bootstrap/cache/
sudo chown -R www-data:www-data .
```

### 7️⃣ Tester en production

Ouvrir dans un navigateur :
```
https://yaquoicesoir.prigent.site/backoffice
```

## Vérification

```bash
# Vérifier les logs
tail -f storage/logs/laravel.log

# Tester l'API
curl https://yaquoicesoir.prigent.site/backoffice

# Tester une commande
curl -X POST https://yaquoicesoir.prigent.site/backoffice/command/db:show \
  -H "Content-Type: application/json" \
  -d '{}'
```

## Troubleshooting

### Page blanche

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Vérifier les logs
tail -50 storage/logs/laravel.log

# Recacher tout
php artisan cache:clear && php artisan config:cache
```

### Erreur 404

```bash
# Routes
php artisan route:cache
php artisan route:clear

# Redémarrer les services
sudo systemctl restart php-fpm
sudo systemctl restart apache2
```

### Permissions refusées

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api
sudo chown -R www-data:www-data storage/
sudo chown -R www-data:www-data bootstrap/cache/
chmod -R 775 storage/
chmod -R 775 bootstrap/cache/
```

### Commande ne s'exécute pas

```bash
# Vérifier les permissions de exécution
ls -la app/Http/Controllers/BackofficeController.php

# Vérifier le fichier existe
php artisan tinker
>>> app('Illuminate\Routing\RoutingServiceProvider')->boot();
>>> route('backoffice.index');

# Exit tinker
>>> exit
```

## ✅ Checklist post-déploiement

- [ ] Git pull réussi
- [ ] Fichiers présents
- [ ] Cache vidé
- [ ] Config recachée
- [ ] Routes recachées
- [ ] Permissions correctes
- [ ] Page /backoffice accessible
- [ ] Boutons fonctionnent
- [ ] Output affichage
- [ ] Stats se mettent à jour

## 📝 Commandes rapides

```bash
# Depuis le répertoire api
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Déploiement rapide
git pull origin main && \
php artisan cache:clear && \
php artisan config:clear && \
php artisan cache:cache && \
php artisan config:cache && \
php artisan route:cache && \
sudo systemctl restart php-fpm

# Vérifier
curl -s https://yaquoicesoir.prigent.site/backoffice | head -20
```

## 🎯 Après le déploiement

1. **Tester le backoffice**
   ```
   https://yaquoicesoir.prigent.site/backoffice
   ```

2. **Lancer tv:update**
   - Cliquer sur "Lancer"
   - Attendre la fin
   - Vérifier les images

3. **Vérifier l'API**
   ```bash
   curl https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-08
   ```

4. **Utiliser pour maintenance**
   - Vider caches
   - Mettre à jour TV
   - Redéployer configs

## ⚠️ Important

- **Ne pas committer** les fichiers `production/fixdb/`
- **Garder** les credentials dans `fixdb/` (local uniquement)
- **Backuper** avant gros changements
- **Tester** avant en staging

## 📞 Support

Documentation complète : `backend/BACKOFFICE.md`
