# 🚀 YaQuoiCeSoir - Production Deployment Checklist

## Résumé du problème
L'API en production retourne : `SQLSTATE[HY000] [2002] Connection refused`

**Cause racine** : MySQL n'est pas accessible ou mal configuré en production.

---

## ✅ Étapes de résolution

### 1️⃣ Vérifier MySQL sur le serveur de production

**Sur le serveur** (`yaquoicesoir.prigent.site`):

```bash
# Vérifier que MySQL est installé et actif
sudo systemctl status mysql
# ou
sudo systemctl status mariadb

# Démarrer si nécessaire
sudo systemctl start mysql
sudo systemctl enable mysql
```

### 2️⃣ Créer la base de données et l'utilisateur

```bash
sudo mysql -u root -p
```

Ensuite, exécuter en MySQL :

```sql
-- Créer la BD
CREATE DATABASE IF NOT EXISTS yaquoicesoir CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Créer l'utilisateur (à adapter)
CREATE USER IF NOT EXISTS 'yaquoicesoir'@'localhost' IDENTIFIED BY 'VOTRE_MOT_DE_PASSE_SECURISE';

-- Donner les droits
GRANT ALL PRIVILEGES ON yaquoicesoir.* TO 'yaquoicesoir'@'localhost';
FLUSH PRIVILEGES;
QUIT;
```

### 3️⃣ Configurer le fichier .env en production

**Chemin** : `/home/yaquoicesoir/production/backend/.env`

Basé sur `backend/.env.production` du repository :

```bash
cp backend/.env.production /path/to/production/backend/.env
```

Puis adapter les valeurs :

```env
APP_ENV=production
APP_DEBUG=false
APP_URL=https://yaquoicesoir.prigent.site

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=yaquoicesoir
DB_USERNAME=yaquoicesoir
DB_PASSWORD=VOTRE_MOT_DE_PASSE
```

### 4️⃣ Importer les données

```bash
cd /path/to/production/backend

# Générer la clé Laravel si nécessaire
php artisan key:generate

# Exécuter les migrations
php artisan migrate --force

# Si vous avez un fichier SQL d'import
mysql -u yaquoicesoir -p yaquoicesoir < /path/to/import_data.sql
```

### 5️⃣ Vérifier les permissions

```bash
# Permissions de stockage
sudo chown -R www-data:www-data /path/to/production/backend/storage
sudo chown -R www-data:www-data /path/to/production/backend/bootstrap/cache

chmod -R 775 /path/to/production/backend/storage
chmod -R 775 /path/to/production/backend/bootstrap/cache
```

### 6️⃣ Tester la connexion

```bash
# Depuis le serveur
cd /path/to/production/backend

# Test 1: Connexion BD
php artisan tinker
>>> DB::connection()->getPdo();
>>> exit;

# Test 2: Via curl
curl https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-04

# Test 3: Vérifier les logs
tail -f storage/logs/laravel.log
```

---

## 📊 Diagnostic automatisé

Un script de diagnostic est disponible :

```bash
bash scripts/production-diagnostic.sh
```

Il vérifie :
- ✓ MySQL installé et actif
- ✓ Connexion à la BD
- ✓ Fichiers Laravel
- ✓ Web server
- ✓ Permissions
- ✓ API connectivity

---

## 🔗 Commandes essentielles pour la production

```bash
# Naviguer vers le backend
cd /path/to/production/backend

# Afficher les logs en temps réel
tail -f storage/logs/laravel.log

# Menu interactif (si CLI disponible)
php artisan app:interactive-menu

# Exporter la BD
mysqldump -u yaquoicesoir -p yaquoicesoir > backup_$(date +%Y%m%d).sql

# Importer la BD
mysql -u yaquoicesoir -p yaquoicesoir < data.sql

# Optimiser pour la production
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

---

## 🆘 Dépannage courant

### Erreur : "Connection refused"
- [ ] MySQL n'est pas actif → `sudo systemctl start mysql`
- [ ] .env mal configuré → Vérifier `DB_HOST`, `DB_USERNAME`, `DB_PASSWORD`
- [ ] Port MySQL fermé → Vérifier `DB_PORT` (défaut: 3306)

### Erreur : "Access denied"
- [ ] Mauvais mot de passe → Vérifier `DB_PASSWORD` dans .env
- [ ] Utilisateur MySQL n'existe pas → Le créer
- [ ] Permissions insuffisantes → `GRANT ALL PRIVILEGES`

### Erreur : "Unknown database"
- [ ] Base n'existe pas → `CREATE DATABASE yaquoicesoir`
- [ ] Mauvais nom → Vérifier `DB_DATABASE` dans .env

### API lente ou timeout
- [ ] Pas d'index sur les colonnes → `php artisan migrate:refresh`
- [ ] Fichiers non cachés → `php artisan config:cache`

---

## 📝 Notes importantes

1. **Jamais en development mode** : `APP_DEBUG=false` en production
2. **Sauvegarder régulièrement** : `mysqldump` quotidien
3. **Logs** : Vérifier `storage/logs/laravel.log` en cas de problème
4. **SSL/TLS** : S'assurer que le certificat est valide
5. **Backups** : Garder des copies de `.env` et des données

---

## 📞 Support

Consultez la documentation complète :
- **PRODUCTION_SETUP.md** - Guide complet de déploiement
- **backend/README.md** - Documentation backend
- **DEVELOPMENT.md** - Guide de développement
