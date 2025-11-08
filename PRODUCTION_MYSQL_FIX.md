# 🔧 Production MySQL Connection Fix

## Le problème

L'API retourne :
```
SQLSTATE[HY000] [2002] Connection refused
```

**Cause** : Le fichier `.env` en production utilise `DB_HOST=127.0.0.1` au lieu de `DB_HOST=localhost`

## Solution

Le fichier `.env` qui compte c'est celui dans `/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api/.env`

### Étapes à suivre SUR LE SERVEUR DE PRODUCTION

#### 1️⃣ Vérifier la configuration actuelle

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api
cat .env | grep DB_HOST
```

**Si vous voyez `DB_HOST=127.0.0.1`** → il faut corriger ❌

#### 2️⃣ Corriger le fichier .env

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Faire une sauvegarde
cp .env .env.backup

# Éditer le fichier
nano .env
```

**Chercher la ligne :**
```
DB_HOST=127.0.0.1
```

**La remplacer par :**
```
DB_HOST=localhost
```

**Sauvegarder :** `Ctrl+X`, `Y`, `Entrée`

#### 3️⃣ Alternative : commande sed automatique

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Sauvegarder d'abord
cp .env .env.backup.$(date +%Y%m%d-%H%M%S)

# Remplacer 127.0.0.1 par localhost
sed -i 's/DB_HOST=127\.0\.0\.1/DB_HOST=localhost/g' .env

# Vérifier
cat .env | grep DB_HOST
```

#### 4️⃣ Appliquer les changements

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Vider les caches
php artisan cache:clear
php artisan config:clear
php artisan config:cache

# Redémarrer les services si nécessaire
sudo systemctl restart mysql
```

#### 5️⃣ Tester la connexion

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Test 1: Connexion MySQL directe
mysql -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;"

# Test 2: Laravel
php artisan db:show

# Test 3: API
curl https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-08
```

## Script automatisé

Un script est disponible pour faire tout automatiquement :

```bash
# Sur le serveur de production:
bash ~/fix-prod-mysql.sh
```

Ou depuis le repo Git :

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs
git pull origin main
bash fix-prod-mysql.sh
```

## Contenu correct du .env en production

```env
APP_NAME="YaQuoiCeSoir Backend"
APP_ENV=production
APP_DEBUG=false
APP_URL=https://yaquoicesoir.prigent.site
APP_KEY=your-key-here

LOG_CHANNEL=single
LOG_LEVEL=error

DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=yaquoicesoir
DB_USERNAME=yaquoicesoir
DB_PASSWORD=REDACTED_TVDB_PASSWORD

CACHE_DRIVER=file
SESSION_DRIVER=file
QUEUE_CONNECTION=sync
```

## Troubleshooting

### Si ça ne marche toujours pas

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Vérifier les logs
tail -f storage/logs/laravel.log

# Vérifier les permissions
ls -la | grep ".env"
ls -la storage/

# Vérifier MySQL
sudo systemctl status mysql
mysql -h localhost -u root -p -e "SHOW PROCESSLIST;"

# Vérifier que l'utilisateur existe
mysql -h localhost -u root -p -e "SELECT User, Host FROM mysql.user WHERE User='yaquoicesoir';"
```

### Erreur "Permission denied"

```bash
# Vérifier les permissions du fichier .env
ls -la .env

# Le owner doit être www-data
sudo chown www-data:www-data .env
sudo chmod 640 .env
```

## Points importants

⚠️ **Important !**

- Le fichier `.env` qui compte est dans `/srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api/.env`
- Le dossier `./production` dans le repo est juste un mount point
- Les changements doivent se faire SUR LE SERVEUR DE PROD

✅ **MySQL fonctionne avec :**
- `DB_HOST=localhost` (Socket Unix local)
- `DB_HOST=127.0.0.1` (Ne fonctionne PAS sur ce serveur)

**Utiliser toujours `localhost` !**
