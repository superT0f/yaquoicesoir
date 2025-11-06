# 🚨 Production Emergency Guide

## Problèmes rencontrés

```
errno=28 No space left on device
SQLSTATE[HY000] [2002] Connection refused
```

## Solutions rapides

### 1️⃣ Disque plein (errno=28)

**Symptômes :**
- Erreur "No space left on device"
- Laravel ne peut pas écrire les logs
- API répond avec erreurs

**Solutions (sur le serveur) :**

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Vérifier l'espace disque
df -h

# Nettoyer les logs Laravel
rm -f storage/logs/*.log
# ou archive les anciens
find storage/logs/ -name "*.log" -mtime +7 -delete

# Vider le log courant s'il est trop gros (> 100MB)
> storage/logs/laravel.log

# Nettoyer les caches
php artisan cache:clear
php artisan config:clear

# Nettoyer bootstrap cache
rm -f bootstrap/cache/*.php
```

**Vérifier après :**
```bash
df -h
du -sh storage/logs/
```

### 2️⃣ MySQL Connection Refused

**Symptômes :**
- Erreur SQLSTATE[HY000] [2002]
- API retourne "Connection refused"

**Solutions (sur le serveur) :**

```bash
# Vérifier que MySQL est actif
sudo systemctl status mysql

# Si arrêté, redémarrer
sudo systemctl restart mysql
sudo systemctl enable mysql

# Tester la connexion
mysql -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;"

# Vérifier les logs MySQL
sudo tail -f /var/log/mysql/error.log

# Vérifier les droits utilisateur MySQL
mysql -h localhost -u root -p -e "SELECT User, Host FROM mysql.user WHERE User='yaquoicesoir';"

# Si l'utilisateur n'existe pas, le créer :
mysql -h localhost -u root -p << EOF
CREATE USER 'yaquoicesoir'@'localhost' IDENTIFIED BY 'REDACTED_TVDB_PASSWORD';
GRANT ALL PRIVILEGES ON yaquoicesoir.* TO 'yaquoicesoir'@'localhost';
FLUSH PRIVILEGES;
EOF
```

### 3️⃣ Vérifier la configuration Laravel

```bash
cd /srv/data/web/vhosts/yaquoicesoir.prigent.site/htdocs/api

# Vérifier le .env
cat .env | grep DB_

# Doit afficher :
# DB_CONNECTION=mysql
# DB_HOST=localhost
# DB_DATABASE=yaquoicesoir
# DB_USERNAME=yaquoicesoir
# DB_PASSWORD=REDACTED_TVDB_PASSWORD

# Tester Laravel
php artisan tinker
>>> DB::connection()->getPdo();
>>> exit;

# Si OK, affiche l'objet PDO
# Si erreur, vérifier les logs
tail -f storage/logs/laravel.log
```

## Script de diagnostic automatisé

Depuis le répertoire du projet :

```bash
bash fix-production-emergency.sh
```

Il va :
1. ✅ Afficher l'espace disque
2. ✅ Nettoyer les logs
3. ✅ Vider les caches
4. ✅ Tester MySQL
5. ✅ Vérifier la config
6. ✅ Tester l'API

## Ordre des étapes recommandé

1. **Libérer l'espace disque** (priorité 1)
   ```bash
   rm -f storage/logs/laravel.log
   php artisan cache:clear
   ```

2. **Vérifier MySQL**
   ```bash
   sudo systemctl restart mysql
   mysql -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" -e "SELECT 1;"
   ```

3. **Vérifier .env**
   ```bash
   cat .env | grep DB_
   # Assurer DB_HOST=localhost (pas 127.0.0.1)
   ```

4. **Tester l'API**
   ```bash
   curl https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-06
   ```

## Commandes utiles

```bash
# Voir l'espace utilisé par répertoire
du -sh ./storage/*

# Nettoyer tout en une commande
php artisan cache:clear && \
rm -f storage/logs/laravel.log && \
rm -f bootstrap/cache/*.php && \
php artisan config:cache

# Redémarrer MySQL
sudo systemctl restart mysql

# Vérifier les connectés à MySQL
mysql -h localhost -u root -p -e "SHOW PROCESSLIST;"

# Vérifier la base de données
mysql -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" yaquoicesoir -e "SELECT COUNT(*) FROM programmes;"
```

## Si tout échoue

1. Contacter l'hébergeur pour :
   - Augmenter l'espace disque
   - Vérifier les services MySQL
   - Vérifier la configuration réseau

2. Vérifier les logs :
   ```bash
   tail -f storage/logs/laravel.log
   sudo tail -f /var/log/mysql/error.log
   tail -f /var/log/apache2/error.log  # ou nginx
   ```

3. Créer une sauvegarde avant modifications :
   ```bash
   mysqldump -h localhost -u yaquoicesoir -p"REDACTED_TVDB_PASSWORD" yaquoicesoir > backup.sql
   ```
