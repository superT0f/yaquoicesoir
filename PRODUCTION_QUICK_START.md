# 🚀 Quick Start - Activation Production

Sur le serveur de production, exécuter dans le répertoire du projet :

## Étape 1 : Télécharger les scripts

```bash
cd /path/to/yaquoicesoir

# Les scripts sont déjà disponibles:
ls -la test-db-access.sh config-production-db.sh
```

## Étape 2 : Tester l'accès à la base de données

```bash
chmod +x test-db-access.sh
./test-db-access.sh
```

**Résultat attendu :**
```
✅ MySQL accessible
✅ Database 'yaquoicesoir' accessible
✅ Tables found
✅ Sample data visible
```

## Étape 3 : Configurer automatiquement

```bash
chmod +x config-production-db.sh
./config-production-db.sh
```

Ce script va :
1. ✅ Vérifier la connexion MySQL
2. ✅ Créer/mettre à jour `.env`
3. ✅ Tester Laravel
4. ✅ Exécuter les migrations
5. ✅ Tester l'API

## Étape 4 : Vérification manuelle (si besoin)

```bash
# Test simple MySQL
mysql -h 127.0.0.1 -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" yaquoicesoir -e "SELECT COUNT(*) as programme_count FROM programmes;"

# Test Laravel
cd production/backend
php artisan tinker
>>> DB::table('programmes')->count();

# Test API
curl https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-06
```

## Troubleshooting

### Erreur : "Connection refused"
```bash
# Vérifier que MySQL est actif
sudo systemctl status mysql

# Démarrer si nécessaire
sudo systemctl start mysql
sudo systemctl enable mysql
```

### Erreur : "Access denied"
```bash
# Vérifier les credentials
mysql -h 127.0.0.1 -u root -p
SELECT User, Host FROM mysql.user WHERE User='yaquoicesoir';
```

### Erreur : "Database doesn't exist"
```bash
# Créer la base
mysql -u root -p -e "CREATE DATABASE yaquoicesoir;"
```

### API ne répond pas
```bash
# Vérifier les logs
tail -f production/backend/storage/logs/laravel.log

# Vérifier les permissions
ls -la production/backend/storage/
```

## Configuration

Les credentials sont :
```
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=yaquoicesoir
DB_USER=yaquoicesoir
DB_PASS=REDACTED_TVDB_PASSWORD
```

Ces valeurs sont automatiquement insérées dans `production/backend/.env` par le script.

## Fichiers importants

- `config-production-db.sh` - Script d'installation complet
- `test-db-access.sh` - Test rapide de connexion
- `DB_CONFIG.md` - Référence de configuration
- `PRODUCTION_FIX.md` - Guide de dépannage complet
- `PRODUCTION_SETUP.md` - Guide détaillé de déploiement
