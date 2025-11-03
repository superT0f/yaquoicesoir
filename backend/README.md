# YaQuoiCeSoir - Backend Laravel

Backend API Laravel 12 pour YaQuoiCeSoir - Guide TV des programmes prime time.

## 🚀 Quick Start

### Développement Local

```bash
# Installation
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate

# Import des données TV
php artisan tv:update

# Lancer le serveur
php artisan serve
# API disponible sur: http://localhost:8000/api
```

### Production

⚠️ **Ne PAS utiliser `artisan serve` en production!**

Utiliser Apache/Nginx + PHP-FPM. Voir [PRODUCTION_DEPLOYMENT.md](../docs/PRODUCTION_DEPLOYMENT.md)

```bash
# Build production
composer install --no-dev --optimize-autoloader
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Le serveur web doit pointer vers: backend/public/
```

## 📋 API Endpoints

### GET `/api/programmes`

Récupère les programmes prime time pour une date donnée.

**Paramètres:**
- `date` (required): Date au format `YYYY-MM-DD`

**Exemple:**
```bash
curl "http://localhost:8000/api/programmes?date=2025-11-01"
```

**Réponse:**
```json
{
  "date": "2025-11-01",
  "programmes": [
    {
      "prime_time_slot": 1,
      "channel": "TF1",
      "channel_id": "C1.api.telerama.fr",
      "icon_url": "http://localhost:8000/channel_logos/tf1.png",
      "title": "Le Film du Soir",
      "description": "Un film passionnant...",
      "start_time": "2025-11-01 20:45:00",
      "stop_time": "2025-11-01 22:30:00",
      "category": "Film",
      "rating": null,
      "duration_minutes": 105,
      "program_icon_url": "http://localhost:8000/images/progs/abc123.jpg",
      "category_type": "movie",
      "importance_score": 85,
      "has_original_image": true
    }
  ]
}
```

## 🛠️ Commandes Artisan

### Import & Mise à Jour

```bash
# Mise à jour complète (import XMLTV + download images)
php artisan tv:update

# Import XMLTV seulement (prime time 19h-23h)
php artisan xmltv:import --prime-time-only

# Import tous les programmes
php artisan xmltv:import --all-programs

# Import avec téléchargement des images
php artisan xmltv:import --download-images --prime-time-only
```

### Téléchargements

```bash
# Télécharger les logos des chaînes
php artisan channels:download-logos

# Télécharger les images des programmes
php artisan images:download
```

### Export & Sync Production

```bash
# Export SQL (avec gzip)
php artisan export:sql --gzip

# Upload SQL vers production (via SSHFS)
php artisan upload:sql --export

# Sync complet (obsolète, utiliser Adminer)
php artisan sync:production
```

## 📊 Base de Données

### Tables

**channels** (457 chaînes):
- `channel_id` (PK)
- `display_name`
- `icon_url`
- Timestamps

**programmes** (465 prime time):
- `id` (PK)
- `channel_id` (FK)
- `title`
- `description`
- `start_time`
- `stop_time`
- `category`
- `rating`
- `icon_url`
- `prime_time_slot` (1, 2, 3) ⭐
- `is_prime_time` (boolean) ⭐
- `importance_score` (int) ⭐
- Timestamps

⭐ = Colonnes optimisées pour performance

### Migrations

```bash
# Exécuter les migrations
php artisan migrate

# Reset complet
php artisan migrate:fresh

# Rollback
php artisan migrate:rollback
```

### Index Optimisés

```sql
-- Index pour requêtes prime time
INDEX idx_programmes_prime_time (prime_time_slot, is_prime_time, start_time)
INDEX idx_programmes_channel_time (channel_id, start_time)
INDEX idx_programmes_score (importance_score DESC)
```

## 🎯 Logique Prime Time

### Calcul des Scores (à l'import)

Les scores sont calculés **une seule fois à l'import** et stockés en base:

```php
Score = Base Catégorie + Bonus Slot + Bonus Durée + Bonus Heure

Base Catégorie (× 10):
- Film: 50 points
- Série/Sport: 40 points
- Documentaire: 30 points
- Journal: 10 points
- Autre: 20 points

Bonus Slot Prime Time: +20 points
Bonus Durée (≥90min): +15 points
Bonus Heure de Pointe (20h): +10 points
```

### Créneaux Prime Time

```
Slot 1: 20:35 - 22:00  (créneau principal)
Slot 2: 22:00 - 00:00  (seconde partie de soirée)
Slot 3: 00:00 - 02:00  (fin de soirée)
```

Programmes filtrés: **19h - 23h59** (is_prime_time = 1)

### Pourquoi en Base?

✅ **Performance**: Calcul 1 fois vs à chaque requête  
✅ **Cohérence**: Scores identiques pour tous  
✅ **Requêtes SQL**: Simple `WHERE prime_time_slot = 1`  
✅ **Index optimisés**: Recherche ultra-rapide  

## 🔧 Configuration

### Fichier .env

```env
# App
APP_NAME="YaQuoiCeSoir Backend"
APP_ENV=local
APP_DEBUG=true
APP_URL=http://localhost:8000

# Database
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=yaquoicesoir
DB_USERNAME=yaquoicesoir
DB_PASSWORD=

# Production
PRODUCTION_PATH=../production
ADMINER_URL="https://yaquoicesoir.prigent.site/_adminer/adminer-5.4.1.php?username=yaquoicesoir&db=yaquoicesoir&import="
```

### Config Production (config/production.php)

```php
return [
    'adminer_url' => env('ADMINER_URL'),
    'production_path' => env('PRODUCTION_PATH'),
    'database' => [
        'host' => env('PRODUCTION_DB_HOST'),
        'port' => env('PRODUCTION_DB_PORT'),
        'database' => env('PRODUCTION_DB_DATABASE'),
        'username' => env('PRODUCTION_DB_USERNAME'),
    ],
];
```

## 📦 Structure

```
backend/
├── app/
│   ├── Console/Commands/      # 8 commandes Artisan
│   ├── Http/Controllers/      # API Controllers
│   ├── Models/                # Eloquent Models
│   └── Services/              # Business Logic
├── bootstrap/
├── config/                    # Configuration files
├── database/
│   └── migrations/            # 3 migrations
├── public/                    # Web root
│   ├── index.php             # Entry point
│   ├── .htaccess
│   └── images/               # Uploaded images
├── routes/
│   └── api.php               # API routes
├── storage/                   # Logs, cache, uploads
└── vendor/                    # Composer dependencies
```

## 🧪 Tests

```bash
# Tester l'API
curl "http://localhost:8000/api/programmes?date=2025-11-01" | jq

# Vérifier la base
php artisan db:show

# Lister les routes
php artisan route:list

# Infos système
php artisan about
```

## 🐛 Troubleshooting

### Erreur "No application encryption key"

```bash
php artisan key:generate
```

### Cache corrompu

```bash
php artisan cache:clear
php artisan config:clear
php artisan route:clear
php artisan view:clear
```

### Permissions storage

```bash
chmod -R 775 storage bootstrap/cache
```

### Base de données

```bash
# Tester la connexion
php artisan db:show

# Reset complet
php artisan migrate:fresh
php artisan tv:update
```

### Production: "Connection refused" ou "No space left"

Sur Gandi, MySQL utilise TCP sur localhost (pas de socket):

```bash
# Vérifier la config (depuis le repo local avec production monté)
make prod-fix-db
make prod-logs-view
make prod-logs-clear

# Ou manuellement
cd production/api
grep DB_ .env
> storage/logs/laravel.log  # Clear logs
```

**Configuration requise dans `.env` production:**
- `DB_HOST=localhost`
- `DB_PORT=3306`
- `LOG_CHANNEL=daily` (rotation automatique)
- `LOG_LEVEL=error` (moins verbeux)

**Ne PAS définir `DB_SOCKET`** sur l'hébergement Gandi.

## 📚 Documentation

- [Guide Migration Laravel 12](../docs/MIGRATION_LARAVEL_12.md)
- [Déploiement Production](../docs/PRODUCTION_DEPLOYMENT.md)
- [Sync Adminer](../docs/ADMINER_UPLOAD_GUIDE.md)
- [Laravel 12 Docs](https://laravel.com/docs/12.x)

## 🚀 Performance

### Optimisations Appliquées

- ✅ Scores pré-calculés en base
- ✅ Index optimisés sur colonnes clés
- ✅ Filtrage prime time (75% réduction)
- ✅ Eager loading (with relations)
- ✅ Caches Laravel (config, route, view)
- ✅ Composer optimized autoloader

### Métriques

- Import XMLTV: ~10s (465 programmes)
- API Response: <50ms
- Export SQL: ~2s (62KB gzipped)
- Taille base: ~1.5MB (prime time only)

## 📝 Changelog

### v2.0.0 - Migration Laravel

- ✅ Migration Python → Laravel 12
- ✅ API RESTful
- ✅ Logique prime time en BDD
- ✅ Export/Sync optimisé
- ✅ Commands Artisan
- ✅ Documentation complète

## 👥 Contribution

Pour contribuer, voir [CONTRIBUTING.md](../CONTRIBUTING.md)

## 📄 License

MIT License - voir [LICENSE](../LICENSE)
