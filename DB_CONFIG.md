# Production Database Configuration

Configuration de la base de données pour la production :

```bash
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=yaquoicesoir
DB_USER=yaquoicesoir
DB_PASS=REDACTED_TVDB_PASSWORD
```

## Fichiers à adapter

### 1. Laravel .env (backend/.env)

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=yaquoicesoir
DB_USERNAME=yaquoicesoir
DB_PASSWORD=REDACTED_TVDB_PASSWORD
```

### 2. Test de connexion

```bash
# Vérifier que MySQL est accessible
mysql -h 127.0.0.1 -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;"

# Vérifier la base existe
mysql -h 127.0.0.1 -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SHOW DATABASES;"

# Vérifier les tables
mysql -h 127.0.0.1 -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" yaquoicesoir -e "SHOW TABLES;"
```

### 3. Configuration Laravel

```bash
cd /path/to/production/backend

# Générer APP_KEY si absent
php artisan key:generate --force

# Tester la connexion
php artisan tinker
>>> DB::connection()->getPdo();
>>> exit;

# Exécuter les migrations
php artisan migrate --force

# Tester l'API
curl https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-06
```

## Script automatisé

Un script de configuration automatisée est disponible:

```bash
chmod +x config-production-db.sh
./config-production-db.sh
```

Il va:
1. ✅ Vérifier la connexion MySQL
2. ✅ Créer/mettre à jour le .env
3. ✅ Tester la connexion Laravel
4. ✅ Exécuter les migrations
5. ✅ Tester l'API
