# 🚀 Déploiement Backoffice en Production

## 🔐 Authentification

Le backoffice est **protégé par mot de passe**. Ajouter à `.env` en production:

```bash
BACKOFFICE_PASSWORD=YourSecurePassword
```

Sans cette variable, le mot de passe par défaut est: `admin`

## Prérequis

```bash
SSH vers: 4144916@console.dc2.gpaas.net
Password: hackthis42
```

## Étapes de déploiement

### 1️⃣ Accès à la production

```bash
# Production n'a pas Git - les fichiers sont déployés manuellement
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api
```

### 2️⃣ Vérifier les fichiers

```bash
# Vérifier le controller
ls -la app/Http/Controllers/BackofficeController.php

# Vérifier la middleware
ls -la app/Http/Middleware/BackofficeAuth.php

# Vérifier les routes
grep -A 5 "backoffice" routes/api.php
```

### 3️⃣ Vider les caches Laravel

```bash
php artisan cache:clear
php artisan config:clear
php artisan view:clear
```

### 4️⃣ Recacher la configuration

```bash
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

### 5️⃣ Vérifier les permissions

```bash
chmod -R 755 .
chmod -R 775 storage/
chmod -R 775 bootstrap/cache/
sudo chown -R www-data:www-data .
```

### 6️⃣ Redémarrer PHP-FPM

```bash
sudo systemctl restart php-fpm
```

### 7️⃣ Tester en production

Ouvrir dans un navigateur :
```
https://yaquoicesoir.prigent.site/api/backoffice/
```

> **⚠️ Important**: L'URL **DOIT** contenir `/api/`

## Vérification

```bash
# Vérifier les logs
tail -f storage/logs/laravel.log

# Tester l'API (GET login form)
curl https://yaquoicesoir.prigent.site/api/backoffice/login

# Tester authentication
curl -X POST https://yaquoicesoir.prigent.site/api/backoffice/authenticate \
  -H "Content-Type: application/json" \
  -d '{"password":"admin"}'

# Tester une commande (nécessite session valide)
curl -X POST https://yaquoicesoir.prigent.site/api/backoffice/command/db:show \
  -H "Content-Type: application/json" \
  -d '{}' \
  -b "PHPSESSID=your_session_id"
```

## Troubleshooting

### Erreur 404 sur /api/backoffice

```bash
# Routes pas recachées
php artisan route:clear

# Recacher
php artisan route:cache

# Redémarrer PHP-FPM
sudo systemctl restart php-fpm
```

### Page blanche (500 error)

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Vérifier les logs
tail -50 storage/logs/laravel.log

# Recacher tout
php artisan cache:clear
php artisan config:clear
php artisan config:cache

# Vérifier fichier .env
cat .env | grep -E "^[A-Z_]"
```

### Permissions refusées

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api
sudo chown -R www-data:www-data storage/
sudo chown -R www-data:www-data bootstrap/cache/
chmod -R 775 storage/
chmod -R 775 bootstrap/cache/
```

### .env corrupted

```bash
# Utiliser le BackofficeController qui nettoie automatiquement
# Ou manuellement:
python3 << 'EOF'
import re
with open('.env', 'r') as f:
    lines = f.readlines()
clean = [l.rstrip() for l in lines 
         if l.strip() and '<' not in l and '>' not in l 
         and re.match(r'^[A-Z_][A-Z0-9_]*=', l.rstrip())]
with open('.env', 'w') as f:
    f.write('\n'.join(clean) + '\n')
EOF
```

## ✅ Checklist post-déploiement

- [ ] Fichiers déployés (BackofficeController, middleware)
- [ ] Cache vidé
- [ ] Config recachée
- [ ] Routes recachées
- [ ] Permissions correctes
- [ ] Page `/api/backoffice/` accessible
- [ ] Login form affiche
- [ ] Authentification fonctionne
- [ ] Boutons fonctionnent
- [ ] Output affichage
- [ ] Stats se mettent à jour

## 📝 Commandes rapides

```bash
# Depuis le répertoire api
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Déploiement rapide (quand fichiers sont en place)
php artisan cache:clear && \
php artisan config:clear && \
php artisan config:cache && \
php artisan route:cache && \
sudo systemctl restart php-fpm

# Vérifier
curl -s https://yaquoicesoir.prigent.site/api/backoffice/login | head -20
```

## 🎯 Accès au Backoffice

1. **URL**: `https://yaquoicesoir.prigent.site/api/backoffice/`
2. **Se connecter** avec le mot de passe (env var `BACKOFFICE_PASSWORD`)
3. **Commandes disponibles**:
   - `tv:update` - Mettre à jour les programmes TV
   - `xmltv:import` - Importer données XMLTV
   - `cache:clear` - Vider le cache
   - `config:cache` - Recacher la config
   - `db:show` - Afficher info BD
   - `migrate` - Exécuter migrations

## ⚠️ Important

- **Production sans Git** - Déployer manuellement via `/production/` ou scripts
- **Backoffice password** - Doit être défini dans `.env`
- **Routes correctes** - Toujours `/api/backoffice/` (pas `/backoffice/`)
- **Permissions** - www-data doit avoir accès à storage/

## 📚 Documentation complète

- Backend: `backend/BACKOFFICE.md`
- Makefile: `make prod-deploy-backoffice`
