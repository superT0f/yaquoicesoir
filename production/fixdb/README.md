# 🚨 Production Emergency Scripts & Deployment

Scripts d'urgence et de déploiement pour production **SANS GIT REQUIS**.

**⚠️ CES FICHIERS NE SONT PAS COMMITÉS DANS GIT**
- À utiliser directement sur le serveur
- Incluent les credentials (local uniquement)

## 📋 Scripts disponibles

### 1. `deploy-backoffice.sh` ⭐ NOUVEAU
Déploiement complet du backoffice en production

```bash
bash deploy-backoffice.sh
```

**Fait:**
- ✅ Vérifie les fichiers
- ✅ Vide les caches Laravel
- ✅ Recache la configuration
- ✅ Redémarre PHP-FPM
- ✅ Teste la connexion BD
- ✅ Affiche les URLs de test

### 2. `verify-production.sh`
Vérification complète et réparation automatique

```bash
bash verify-production.sh
```

### 3. `fix-mysql-host.sh`
Correction rapide du host MySQL

```bash
bash fix-mysql-host.sh
```

### 4. `download-images.sh`
Force le téléchargement des images

```bash
bash download-images.sh
```

### 5. `check-images.sh`
Diagnostic des images

```bash
bash check-images.sh
```

### 6. `check-db-schema.sh`
Vérifier la structure de la BD

```bash
bash check-db-schema.sh
```

### 7. `import-tv-data.sh`
Import manuel des données TV

```bash
bash import-tv-data.sh
```

## 🚀 Workflow de déploiement complet

### Localement (votre machine):

```bash
# 1. Vérifier les fichiers
make backoffice-verify

# 2. Déployer vers ./production/
make push-backoffice

# 3. Voir les instructions
make prod-deploy-backoffice
```

### Sur le serveur de production:

```bash
# 1. Aller au répertoire
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/production/fixdb

# 2. Exécuter le déploiement
bash deploy-backoffice.sh

# 3. Tester
https://yaquoicesoir.prigent.site/backoffice
```

## 📝 Commandes post-déploiement

```bash
# Vérifier les logs
tail -f /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api/storage/logs/laravel.log

# Tester l'API
curl https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-08

# Vérifier les fichiers
ls -la /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api/app/Http/Controllers/BackofficeController.php
```

## 🔐 Credentials

```
DB_HOST=localhost
DB_USER=yaquoicesoir
DB_PASS=REDACTED_TVDB_PASSWORD
DB_NAME=yaquoicesoir
```

## ✅ Checklist post-déploiement

- [ ] Script `deploy-backoffice.sh` exécuté
- [ ] Pas d'erreurs affichées
- [ ] Backoffice accessible: https://yaquoicesoir.prigent.site/backoffice
- [ ] Boutons fonctionnent
- [ ] API répond: /api/programmes

## 🆘 Troubleshooting

### Page blanche

```bash
tail -50 /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api/storage/logs/laravel.log
```

### Permissions refusées

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api
sudo chown -R www-data:www-data .
chmod -R 755 .
chmod -R 775 storage/ bootstrap/cache/
```

### Commande ne s'exécute pas

```bash
# Vérifier que PHP est OK
php -v
php artisan --version

# Vérifier les permissions des scripts
ls -la /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/production/fixdb/
```

## 📚 Documentation

- `DEPLOY_BACKOFFICE.md` - Guide détaillé du déploiement
- `BACKOFFICE.md` - Documentation de l'interface backoffice

## ⚠️ Important

- **Pas de Git requis** - Tous les fichiers sont directement copiés
- **Scripts locaux** - Exécutez sur le serveur production
- **Credentials inclus** - Ne pas committer ces fichiers!
- **Sauvegarde** - Les scripts créent des backups (.env.backup)

## 🎯 Ordre des étapes

1. ✅ Vérifier en local: `make backoffice-verify`
2. ✅ Déployer en local: `make push-backoffice`
3. ✅ Copier les fichiers vers la prod (rsync/scp)
4. ✅ En SSH, exécuter: `bash deploy-backoffice.sh`
5. ✅ Tester: `https://yaquoicesoir.prigent.site/backoffice`

C'est tout! 🎉
