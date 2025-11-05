# Production Setup Guide - YaQuoiCeSoir

## 🔴 Erreur actuelle
```
SQLSTATE[HY000] [2002] Connection refused
```

**Cause** : MySQL n'est pas accessible sur le serveur de production.

## ✅ Solution

### 1. Vérifier que MySQL est installé et actif
```bash
# Sur le serveur de production
sudo systemctl status mysql
# ou
sudo systemctl status mariadb
```

Si MySQL n'est pas actif :
```bash
sudo systemctl start mysql
sudo systemctl enable mysql  # Démarrage automatique
```

### 2. Configurer l'accès à la base de données

#### A. Créer la base de données
```bash
sudo mysql -u root -p
```

```sql
-- Créer la base de données
CREATE DATABASE IF NOT EXISTS yaquoicesoir;

-- Créer l'utilisateur
CREATE USER IF NOT EXISTS 'yaquoicesoir'@'localhost' IDENTIFIED BY 'votre_motdepasse_securise';

-- Donner les permissions
GRANT ALL PRIVILEGES ON yaquoicesoir.* TO 'yaquoicesoir'@'localhost';
FLUSH PRIVILEGES;
```

#### B. Configurer le fichier .env en production

Sur le serveur `/home/yaquoicesoir/production/backend/.env` :

```bash
APP_NAME="YaQuoiCeSoir Backend"
APP_ENV=production
APP_DEBUG=false
APP_URL=https://yaquoicesoir.prigent.site

# Database Configuration
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=yaquoicesoir
DB_USERNAME=yaquoicesoir
DB_PASSWORD=votre_motdepasse_securise

# Logging
LOG_CHANNEL=single
LOG_LEVEL=error
```

### 3. Importer les données

```bash
cd /path/to/production/backend

# Option 1 : Via le menu Laravel
php artisan app:interactive-menu

# Option 2 : Importer un fichier SQL existant
mysql -u yaquoicesoir -p yaquoicesoir < /path/to/import_data.sql
```

### 4. Vérifier la connexion

```bash
# Test de connexion
php artisan migrate:status

# Test de l'API
curl https://yaquoicesoir.prigent.site/api/programmes?date=2025-11-04
```

### 5. Corriger les permissions

```bash
# Permissions pour les fichiers
sudo chown -R www-data:www-data /path/to/production/backend/storage
sudo chown -R www-data:www-data /path/to/production/backend/bootstrap/cache

# Permissions correctes
sudo chmod -R 755 /path/to/production/backend
sudo chmod -R 775 /path/to/production/backend/storage
sudo chmod -R 775 /path/to/production/backend/bootstrap/cache
```

### 6. Configuration Apache/Nginx

#### Pour Apache :
```apache
<VirtualHost *:443>
    ServerName yaquoicesoir.prigent.site
    DocumentRoot /path/to/production/backend/public
    
    <Directory /path/to/production/backend/public>
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog ${APACHE_LOG_DIR}/yaquoicesoir-error.log
    CustomLog ${APACHE_LOG_DIR}/yaquoicesoir-access.log combined
    
    SSLEngine on
    SSLCertificateFile /path/to/cert.pem
    SSLCertificateKeyFile /path/to/key.pem
</VirtualHost>
```

#### Pour Nginx :
```nginx
server {
    listen 443 ssl http2;
    server_name yaquoicesoir.prigent.site;
    root /path/to/production/backend/public;
    
    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;
    
    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }
    
    location ~ \.php$ {
        fastcgi_pass unix:/run/php/php-fpm.sock;
        fastcgi_index index.php;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
    }
}
```

## 📋 Checklist de déploiement

- [ ] MySQL installé et actif
- [ ] Base de données créée
- [ ] Utilisateur MySQL créé avec permissions
- [ ] Fichier `.env` configuré correctement
- [ ] Données importées (migrations + données TV)
- [ ] Permissions des fichiers correctes
- [ ] Web server configuré et actif
- [ ] SSL/TLS configuré
- [ ] API accessible et répond correctement
- [ ] Logs vérifiés pour erreurs

## 🔍 Dépannage

### Vérifier les logs Laravel
```bash
tail -f /path/to/production/backend/storage/logs/laravel.log
```

### Vérifier la connexion MySQL
```bash
mysql -h 127.0.0.1 -u yaquoicesoir -p yaquoicesoir -e "SELECT 1;"
```

### Vérifier les permissions
```bash
ls -la /path/to/production/backend/storage/
```

### Tester la migration
```bash
php artisan migrate --force
php artisan db:seed --force
```

## 📞 Support

Pour plus d'informations, consultez :
- [Backend README](./backend/README.md)
- [Development Guide](./DEVELOPMENT.md)
- Documentation Laravel : https://laravel.com/docs
