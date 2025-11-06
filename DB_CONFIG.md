# Production Database Configuration

Configuration de la base de données pour la production :

```bash
DB_HOST=localhost
DB_PORT=3306
DB_NAME=yaquoicesoir
DB_USER=yaquoicesoir
DB_PASS=REDACTED_TVDB_PASSWORD
```

⚠️ **Important**: Utiliser `localhost` au lieu de `127.0.0.1`
- `localhost` = Socket Unix (plus rapide, local uniquement) ✅
- `127.0.0.1` = TCP/IP (réseau, ne fonctionne pas si MySQL n'écoute pas sur TCP)

## Fichiers à adapter

### 1. Laravel .env (production/backend/.env)

```env
DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=yaquoicesoir
DB_USERNAME=yaquoicesoir
DB_PASSWORD=REDACTED_TVDB_PASSWORD
```

### 2. Test de connexion

```bash
# ✅ Cela fonctionne (socket Unix)
mysql -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;"

# ❌ Cela ne fonctionne PAS (TCP/IP)
mysql -h 127.0.0.1 -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;"

# ✅ Alternative: sans -h (utilise localhost par défaut)
mysql -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;"
```

### 3. Vérifier les tables

```bash
mysql -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" yaquoicesoir -e "SHOW TABLES;"
```

### 4. Configuration Laravel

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
1. ✅ Vérifier la connexion MySQL (utilise localhost)
2. ✅ Créer/mettre à jour le .env
3. ✅ Tester la connexion Laravel
4. ✅ Exécuter les migrations
5. ✅ Tester l'API

## Pourquoi localhost au lieu de 127.0.0.1 ?

| Host | Type | Pros | Cons |
|------|------|------|------|
| `localhost` | Socket Unix | Plus rapide, local uniquement | Pas accès réseau |
| `127.0.0.1` | TCP/IP | Accès réseau possible | Plus lent, nécessite config |

**Pour la production locale**, `localhost` est la meilleure option ! 🎯
