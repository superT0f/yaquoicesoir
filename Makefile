G_PASSWD=***REMOVED***
G_LOGIN=c82ad26c-00cd-11ea-81f0-00163e108e85
G_HOST=sftp.dc2.gpaas.net
TVDB_PASSWORD=***REMOVED***
SYNC_TOKEN=***REMOVED***


.PHONY: all setup frontend import clean help deploy mount umount ingest flutter-setup flutter-run flutter-build-android flutter-build-web flutter-build-all
.PHONY: bump bump-patch bump-minor bump-major menu prod-logs-clear prod-logs-view prod-fix-db sync-production-db push-progs
.PHONY: backoffice-deploy backoffice-verify backoffice-test prod-deploy-backoffice push-backoffice
# Colors for better output
YELLOW=\033[1;33m
GREEN=\033[1;32m
RED=\033[1;31m
BLUE=\033[1;34m
NC=\033[0m

# Config
DB_NAME=yaquoicesoir
XML_FILE=data/xmltv_fr.xml

# Deployment path (default to local ./production if not on DrvFs)
# On WSL, FUSE (sshfs) cannot mount on DrvFs (Windows drives)
IS_WSL_DRVFS := $(shell df -T . 2>/dev/null | grep -q '9p\|drvfs' && echo 'yes' || echo 'no')
ifeq ($(IS_WSL_DRVFS),yes)
    PRODUCTION_PATH ?= /tmp/yaquoicesoir_production
else
    PRODUCTION_PATH ?= ./production
endif
FLUTTER_DIR=frontend

all: help

# Version bumping targets
bump: bump-patch

bump-patch:
	@echo "$(BLUE)🔼 Bumping patch version...$(NC)"
	@cd ${FLUTTER_DIR} && \
	current_version=$$(grep -E '^version:' pubspec.yaml | sed 's/version: //' | tr -d ' ') && \
	echo "Current version: $$current_version" && \
	major_minor=$$(echo $$current_version | cut -d'+' -f1 | sed 's/\.[^.]*$$//') && \
	patch=$$(echo $$current_version | cut -d'+' -f1 | awk -F. '{print $$NF}') && \
	build=$$(echo $$current_version | cut -d'+' -f2) && \
	new_patch=$$((patch + 1)) && \
	new_version="$$major_minor.$$new_patch+$$((build + 1))" && \
	sed -i "s/version: $$current_version/version: $$new_version/" pubspec.yaml && \
	echo "$(GREEN)✓ Version bumped to: $$new_version$(NC)"

bump-minor:
	@echo "$(BLUE)🔼 Bumping minor version...$(NC)"
	@cd ${FLUTTER_DIR} && \
	current_version=$$(grep -E '^version:' pubspec.yaml | sed 's/version: //' | tr -d ' ') && \
	echo "Current version: $$current_version" && \
	major=$$(echo $$current_version | cut -d'+' -f1 | cut -d. -f1) && \
	minor=$$(echo $$current_version | cut -d'+' -f1 | cut -d. -f2) && \
	build=$$(echo $$current_version | cut -d'+' -f2) && \
	new_minor=$$((minor + 1)) && \
	new_version="$$major.$$new_minor.0+$$((build + 1))" && \
	sed -i "s/version: $$current_version/version: $$new_version/" pubspec.yaml && \
	echo "$(GREEN)✓ Version bumped to: $$new_version$(NC)"

bump-major:
	@echo "$(BLUE)🔼 Bumping major version...$(NC)"
	@cd ${FLUTTER_DIR} && \
	current_version=$$(grep -E '^version:' pubspec.yaml | sed 's/version: //' | tr -d ' ') && \
	echo "Current version: $$current_version" && \
	major=$$(echo $$current_version | cut -d'+' -f1 | cut -d. -f1) && \
	build=$$(echo $$current_version | cut -d'+' -f2) && \
	new_major=$$((major + 1)) && \
	new_version="$$new_major.0.0+$$((build + 1))" && \
	sed -i "s/version: $$current_version/version: $$new_version/" pubspec.yaml && \
	echo "$(GREEN)✓ Version bumped to: $$new_version$(NC)"

version:
	@echo "$(BLUE)📋 Current version:$(NC)"
	@cd ${FLUTTER_DIR} && grep "version:" pubspec.yaml

setup:
	@echo "$(BLUE)🚀 Initialisation du projet...$(NC)"
#	@which mysql > /dev/null || (echo "$(RED)❌ MySQL n'est pas installé$(NC)" && exit 1)
	@which node > /dev/null || (echo "$(RED)❌ Node.js n'est pas installé$(NC)" && exit 1)
	@which flutter > /dev/null || (echo "$(RED)❌ Flutter n'est pas installé$(NC)" && exit 1)
	@echo "$(GREEN)✓ Environnement vérifié$(NC)"

frontend:
	@echo "$(BLUE)🎨 Installation des dépendances frontend (Flutter)...$(NC)"
	@cd frontend && flutter pub get
	@echo "$(GREEN)✓ Dépendances frontend installées$(NC)"

dev:
	@echo "$(BLUE)🔧 Lancement du serveur de développement Flutter (Linux)...$(NC)"
	@if [ -f "frontend/libx11fix.so" ]; then \
		echo "$(YELLOW)🔧 Applying X11 fix (LD_PRELOAD)...$(NC)"; \
		cd frontend && LD_PRELOAD=$(CURDIR)/frontend/libx11fix.so flutter run -d linux; \
	else \
		cd frontend && flutter run -d linux; \
	fi

dev-backend:
	@echo "$(BLUE)🚀 Lancement du serveur backend Laravel...$(NC)"
	@echo "$(YELLOW)💡 API disponible sur http://localhost:8000/api$(NC)"
	@cd backend && php artisan serve --host=0.0.0.0 --port=8000

dev-web-flutter:
	@echo "$(BLUE)🌐 Lancement du serveur Flutter en mode développement...$(NC)"
	@echo "$(YELLOW)💡 Ouvrez http://localhost:8080 dans votre navigateur$(NC)"
	@echo "$(YELLOW)⚠️  Assurez-vous que le backend Laravel tourne sur le port 8000 (make dev-backend)$(NC)"
	@cd frontend && flutter run -d web-server --web-port=8080

dev-web:
	@echo "$(BLUE)🌐 Lancement du serveur Web (build production)...$(NC)"
	@echo "$(YELLOW)💡 Ouvrez http://localhost:8080 dans votre navigateur$(NC)"
	@echo "$(YELLOW)⚠️  Assurez-vous que le backend Laravel tourne sur le port 8000 (make dev-backend)$(NC)"
	@echo "$(BLUE)🔨 Building Flutter web...$(NC)"
	@cd frontend && flutter clean && flutter pub get && flutter build web --release
	@echo "$(GREEN)✓ Build complete$(NC)"
	@echo "$(BLUE)🚀 Starting HTTP server on port 8080...$(NC)"
	@cd frontend/build/web && python3 -m http.server 8080

dev-full:
	@echo "$(BLUE)🚀 Lancement complet du serveur de développement...$(NC)"
	@echo "$(YELLOW)⚠️  Démarrez d'abord le backend dans un terminal: make dev-backend$(NC)"
	@echo "$(YELLOW)⚠️  Puis le frontend dans un autre: make dev-web$(NC)"

deploy: flutter-build-web laravel-build push prod-optimize prod-clean deploy-post
	@echo "$(GREEN)✅ Déploiement complet terminé$(NC)"
	@echo "$(BLUE)📝 N'oubliez pas d'importer les données via Adminer:$(NC)"
	@echo "   make sync-via-adminer"

laravel-build:
	@echo "$(BLUE)🔨 Building Laravel for production (locally)...$(NC)"
	@cd backend && composer install --no-dev --optimize-autoloader
	@# We DON'T run artisan config:cache locally as it would cache local .env values
	@# and push them to production. Caching must be done on the production host.
	@echo "$(GREEN)✓ Laravel dependencies built$(NC)"

push: check-prod-link
	@echo "$(YELLOW)⬆️  Pushing frontend content...$(NC)"
	@du -hs ./frontend/build/web/*
	@time rsync -avz --no-owner --no-group ./frontend/build/web/ $(PRODUCTION_PATH)/ \
		&& echo "$(GREEN)✓ Frontend déployé$(NC)" \
		|| (echo "$(RED)❌ Échec du déploiement frontend$(NC)" && exit 1)
	@echo "$(YELLOW)⬆️  Copying production .htaccess...$(NC)"
	@cp config/.htaccess.production $(PRODUCTION_PATH)/.htaccess \
		&& echo "$(GREEN)✓ .htaccess déployé$(NC)" \
		|| echo "$(YELLOW)⚠️  .htaccess non trouvé$(NC)"
	@echo "$(YELLOW)⬆️  Pushing backend content (Laravel)...$(NC)"
	@if [ -d ./backend/app ]; then \
		du -hs ./backend/app/ ./backend/config/ ./backend/public/ 2>/dev/null || true; \
	fi
	@echo "$(YELLOW) Syncing Laravel backend to production (excluding vendor)...$(NC)"
	@time rsync -avz --no-owner --no-group \
		--exclude 'vendor/' \
		--exclude 'storage/logs/*' \
		--exclude 'storage/framework/cache/*' \
		--exclude 'storage/framework/sessions/*' \
		--exclude 'storage/framework/views/*' \
		--exclude 'bootstrap/cache/*.php' \
		--exclude '.env' \
		--exclude '.env.example' \
		--exclude 'node_modules/' \
		--exclude 'tests/' \
		--exclude '.git*' \
		./backend/ $(PRODUCTION_PATH)/api/ \
		&& echo "$(GREEN)✓ Backend Laravel déployé vers $(PRODUCTION_PATH)/api/$(NC)" \
		|| (echo "$(RED)❌ Échec du déploiement backend$(NC)" && exit 1)
	@echo "$(YELLOW)⬆️  Pushing fixdb scripts...$(NC)"
	@mkdir -p $(PRODUCTION_PATH)/fixdb
	@time rsync -avz --no-owner --no-group $(PRODUCTION_PATH)/fixdb/ $(PRODUCTION_PATH)/fixdb/ 2>/dev/null || true

push-images: check-prod-link
	@echo "$(YELLOW)⬆️  Pushing program images to production...$(NC)"
	@mkdir -p $(PRODUCTION_PATH)/api/public/images/progs/
	@time rsync -avz --delete --no-owner --no-group ./backend/public/images/progs/ $(PRODUCTION_PATH)/api/public/images/progs/ \
		&& echo "$(GREEN)✓ Images synchronisées$(NC)" \
		|| (echo "$(RED)❌ Échec de la synchro des images$(NC)" && exit 1)

deploy-post:
	@echo "$(BLUE)🔧 Configuration post-déploiement...$(NC)"
	@if [ -f ./backend/.env.production ]; then \
		echo "$(YELLOW)⚠️  .env.production existe mais ne sera PAS copié en production$(NC)"; \
		echo "$(YELLOW)⚠️  Vous devez configurer manuellement le .env sur le serveur$(NC)"; \
	else \
		echo "$(YELLOW)⚠️  Pas de .env.production trouvé$(NC)"; \
	fi
	@echo "$(YELLOW)📝 Configuration des permissions...$(NC)"
	@echo "$(BLUE)ℹ️  En production, assurez-vous que:$(NC)"
	@echo "   - storage/ et bootstrap/cache/ sont writables"
	@echo "   - Le serveur web pointe vers production/api/public/"
	@echo "   - PHP-FPM est configuré pour Laravel"
	@echo ""
	@echo "$(YELLOW)📦 IMPORTANT: Connectez-vous en SSH et exécutez:$(NC)"
	@echo "   cd ~/vhosts/default/api && composer install --no-dev --optimize-autoloader"
	@echo "   cd ~/vhosts/default/api && php artisan config:cache"
	@echo "   cd ~/vhosts/default/api && php artisan route:cache"
	@echo "   cd ~/vhosts/default/api && php artisan view:cache"
	
check-prod-link:
	@echo "$(YELLOW)🔍 Vérification des sources de production...$(NC)"
	@if [ ! -d "$(PRODUCTION_PATH)" ]; then \
		echo "$(RED)❌ Le dossier production n'existe pas. Exécutez 'make mount' d'abord.$(NC)"; \
		exit 1; \
	fi
	@if grep -q "content=\"yaquoicesoir\"" $(PRODUCTION_PATH)/index.html 2>/dev/null; then \
		echo "$(GREEN)✓ Sources de production valides$(NC)"; \
	else \
		echo "$(RED)❌ Sources de production invalides$(NC)"; \
		exit 1; \
	fi

mount:
	@echo "$(YELLOW)⛰️  Montage du répertoire de production...$(NC)"
	@mkdir -p $(PRODUCTION_PATH)
	@if [ -z "${G_LOGIN}" ] || [ -z "${G_HOST}" ] || [ -z "${G_PASSWD}" ]; then \
		echo "$(RED)❌ Variables d'environnement manquantes: G_LOGIN, G_HOST, G_PASSWD$(NC)"; \
		exit 1; \
	fi
	@echo "$(G_PASSWD)" | sshfs $(G_LOGIN)@$(G_HOST):/vhosts/yaquoicesoir.prigent.site/htdocs/ \
	$(PRODUCTION_PATH) -o password_stdin,StrictHostKeyChecking=no && \
	echo "$(GREEN)✓ Répertoire monté sur $(PRODUCTION_PATH)$(NC)" || \
	(echo "$(RED)❌ Échec du montage$(NC)" && exit 1)

tunnel-mysql:
	@echo "$(BLUE)🔌 Creating SSH tunnel to production MySQL...$(NC)"
	@if [ -z "${G_LOGIN}" ] || [ -z "${G_HOST}" ]; then \
		echo "$(RED)❌ Variables d'environnement manquantes: G_LOGIN, G_HOST$(NC)"; \
		exit 1; \
	fi
	@echo "$(YELLOW)SSH tunnel will be created on port 13306$(NC)"
	@echo "$(YELLOW)You may be prompted for your SSH password$(NC)"
	@echo "$(YELLOW)Press Ctrl+C to close the tunnel when done$(NC)"
	@echo ""
	@echo "$(GREEN)In another terminal, you can now:$(NC)"
	@echo "  cd backend && php artisan sync:production --test"
	@echo "  cd backend && php artisan sync:production"
	@echo ""
	@ssh -o StrictHostKeyChecking=no -L 13306:localhost:3306 ${G_LOGIN}@${G_HOST}

umount:
	@echo "$(YELLOW)⬇️  Démontage du répertoire...$(NC)"
	@if mountpoint -q $(PRODUCTION_PATH); then \
		umount $(PRODUCTION_PATH) && echo "$(GREEN)✓ Répertoire démonté$(NC)"; \
	else \
		echo "$(YELLOW)⚠️  Le répertoire n'est pas monté$(NC)"; \
	fi
	@rmdir $(PRODUCTION_PATH) 2>/dev/null || true

prod-logs-clear:
	@echo "$(YELLOW)🧹 Nettoyage des logs de production...$(NC)"
	@rm -f $(PRODUCTION_PATH)/api/storage/logs/*.log
	@echo "$(GREEN)✓ Logs effacés$(NC)"

prod-clean:
	@echo "$(YELLOW)🧹 Nettoyage des fichiers encombrants en production...$(NC)"
	@rm -f $(PRODUCTION_PATH)/*.apk 2>/dev/null || true
	@rm -f $(PRODUCTION_PATH)/*.apk.sha256 2>/dev/null || true
	@rm -f $(PRODUCTION_PATH)/api/storage/app/public/images/progs/*.png 2>/dev/null || true
	@echo "$(GREEN)✓ Nettoyage terminé$(NC)"

prod-optimize:
	@echo "$(BLUE)🚀 Optimisation de la production (Clear cache)...$(NC)"
	@# Since we are on an SFTP mount, we can't run artisan optimize easily
	@# but we can at least ensure no stale cache files are present
	@rm -f $(PRODUCTION_PATH)/api/bootstrap/cache/config.php
	@rm -f $(PRODUCTION_PATH)/api/bootstrap/cache/routes-v7.php
	@rm -f $(PRODUCTION_PATH)/api/bootstrap/cache/services.php
	@rm -f $(PRODUCTION_PATH)/api/bootstrap/cache/packages.php
	@echo "$(GREEN)✓ Caches de production nettoyés (ils seront régénérés au prochain hit)$(NC)"

prod-logs-view:
	@echo "$(BLUE)📋 Dernières lignes des logs de production:$(NC)"
	@tail -50 ./production/api/storage/logs/laravel.log 2>/dev/null || echo "$(RED)❌ Pas de logs$(NC)"

prod-fix-db:
	@echo "$(BLUE)🔧 Configuration MySQL pour Gandi production...$(NC)"
	@echo "$(YELLOW)Vérification de la configuration DB...$(NC)"
	@grep -E "^(DB_HOST|DB_PORT|DB_DATABASE|DB_USERNAME|LOG_)" ./production/api/.env | head -8
	@echo "$(YELLOW)Cleaning old logs to free space...$(NC)"
	@> ./production/api/storage/logs/laravel.log 2>/dev/null && echo "$(GREEN)✓ Logs cleared$(NC)" || true
	@echo "$(GREEN)✓ Configuration vérifée$(NC)"

dump-sql:
	@echo "$(YELLOW)📦 Génération du dump SQL pour Adminer...$(NC)"
	@cd backend && php artisan export:sql
	@echo "$(GREEN)✓ Dump généré: production/_adminer/adminer.sql.gz$(NC)"
	@ls -lh production/_adminer/adminer.sql.gz 2>/dev/null || echo "$(RED)❌ Fichier non créé$(NC)"
	@echo "$(BLUE)📝 Ouvrez Adminer et le fichier sera auto-importé:$(NC)"
	@echo "   https://yaquoicesoir.prigent.site/_adminer/adminer-5.4.1.php?username=yaquoicesoir&db=yaquoicesoir&import="

# Legacy target - use the one below (line 350) which uses artisan upload:sql

menu:
	@echo "$(BLUE)📺 Lancement du menu interactif...$(NC)"
	@cd backend && php artisan menu

ingest:
	@echo "$(YELLOW)📥 Génération du digest...$(NC)"
	@gitingest . -e LICENSE -e build -e production -e node_modules \
	-e .git -e .vscode -e logs -e src/.env 	-e data/import_data.sql \
	-e data/ -e frontend/images/progs/ -e frontend/linux \
	-e frontend/android -e frontend/windows -e frontend/web \
	-e frontend/.dart_tool -e frontend/pubspec.lock \
	-e backend/vendor/ -e backend/.env -e backend/composer.lock \
	-e backend/storage/
	@echo "$(GREEN)✓ Digest généré$(NC)"
	@ls -lh digest.txt

flutter-setup:
	@echo "$(BLUE)🔄 Configuration de Flutter...$(NC)"
	@cd ${FLUTTER_DIR} && flutter pub get
	@echo "$(GREEN)✓ Flutter configuré$(NC)"

run:flutter-run

flutter-run:
	@echo "$(BLUE)🚀 Lancement de l'application Flutter...$(NC)"
	@if [ -f "${FLUTTER_DIR}/libx11fix.so" ]; then \
		cd ${FLUTTER_DIR} && LD_PRELOAD=$(CURDIR)/${FLUTTER_DIR}/libx11fix.so flutter run; \
	else \
		cd ${FLUTTER_DIR} && flutter run; \
	fi

icons-update:
	@echo "$(BLUE)🖼️  Mise à jour des icônes...$(NC)"
	@cd ${FLUTTER_DIR} && flutter pub run flutter_launcher_icons:main
	@echo "$(GREEN)✓ Icônes mises à jour$(NC)"
	
flutter-build-android:
	@echo "$(BLUE)📱 Construction de l'APK Android...$(NC)"
	@cd ${FLUTTER_DIR} && flutter clean && flutter pub get && flutter build apk --release
	@echo "$(GREEN)✓ APK Android construit: ${FLUTTER_DIR}/build/app/outputs/flutter-apk/app-release.apk$(NC)"
	@echo "$(YELLOW)📋 Version: ${FLUTTER_DIR}/pubspec.yaml$(NC)"
	@cd ${FLUTTER_DIR} && grep "version:" pubspec.yaml

deploy-apk: flutter-build-android
	@echo "$(YELLOW)⬆️  Déploiement de l'APK...$(NC)"
	@time rsync -avz --no-owner --no-group ${FLUTTER_DIR}/build/app/outputs/flutter-apk/app-release.apk* ./production/ \
		&& echo "$(GREEN)✓ APK déployé$(NC)" \
		|| (echo "$(RED)❌ Échec du déploiement de l'APK$(NC)" && exit 1)

flutter-build-web:
	@echo "$(BLUE)🌐 Construction de la version web...$(NC)"
	@cd ${FLUTTER_DIR} && flutter clean && flutter pub get && flutter build web --release
	@echo "$(GREEN)✓ Version web construite: ${FLUTTER_DIR}/build/web/$(NC)"

flutter-build-all: flutter-build-android flutter-build-web
	@echo "$(GREEN)✅ Toutes les versions construites$(NC)"

flutter-clean:
	@echo "$(YELLOW)🧹 Nettoyage des builds Flutter...$(NC)"
	@cd ${FLUTTER_DIR} && flutter clean
	@echo "$(GREEN)✓ Nettoyage terminé$(NC)"


# Commandes Laravel
laravel-install:
	@echo "$(BLUE)📦 Installation de Laravel...$(NC)"
	@cd backend && composer install --no-dev --optimize-autoloader
	@echo "$(GREEN)✓ Laravel installé$(NC)"

# Import TV data with Laravel
tv-update:
	@echo "$(BLUE)📺 Updating TV data (PRIME TIME ONLY: 19h-23h)...$(NC)"
	@cd backend && php artisan tv:update
	@echo "$(GREEN)✓ TV data updated (406 prime time programs)$(NC)"

tv-update-all:
	@echo "$(BLUE)📺 Updating TV data (ALL PROGRAMS)...$(NC)"
	@cd backend && php artisan tv:update --all-programs
	@echo "$(GREEN)✓ TV data updated (all programs)$(NC)"

tv-import:
	@echo "$(BLUE)📥 Importing XMLTV data (PRIME TIME: 19h-23h)...$(NC)"
	@cd backend && php artisan xmltv:import --download --prime-time-only
	@echo "$(GREEN)✓ XMLTV data imported (prime time only)$(NC)"

tv-import-all:
	@echo "$(BLUE)📥 Importing XMLTV data (ALL PROGRAMS)...$(NC)"
	@cd backend && php artisan xmltv:import --download
	@echo "$(GREEN)✓ XMLTV data imported (all programs)$(NC)"

tv-import-with-images:
	@echo "$(BLUE)📥 Importing XMLTV data with images (PRIME TIME)...$(NC)"
	@cd backend && php artisan xmltv:import --download --download-images --prime-time-only
	@echo "$(GREEN)✓ XMLTV data imported with images$(NC)"

download-logos:
	@echo "$(BLUE)🎨 Downloading channel logos...$(NC)"
	@cd backend && php artisan channels:download-logos
	@echo "$(GREEN)✓ Channel logos downloaded$(NC)"

	@cd backend && php artisan programs:download-images
	@echo "$(GREEN)✓ Program images downloaded$(NC)"

podcasts-update:
	@echo "$(BLUE)🎙️  Fetching podcasts...$(NC)"
	@cd backend && php artisan podcasts:fetch
	@echo "$(GREEN)✓ Podcasts updated$(NC)"

podcasts-seed:
	@echo "$(BLUE)🌱 Seeding sample podcasts...$(NC)"
	@cd backend && php artisan db:seed --class=PodcastSeeder
	@echo "$(GREEN)✓ Sample podcasts injected$(NC)"

update-all: tv-update podcasts-update
	@echo "$(GREEN)✅ All data updated$(NC)"

setup-full: setup laravel-setup tv-update podcasts-update
	@echo "$(GREEN)✅ Full project setup complete!$(NC)"

# Production sync commands
sync-production:
	@echo "$(BLUE)🔄 Syncing to production database...$(NC)"
	@cd backend && php artisan sync:production
	@echo "$(GREEN)✓ Production sync completed$(NC)"

sync-production-test:
	@echo "$(BLUE)🔌 Testing production database connection...$(NC)"
	@cd backend && php artisan sync:production --test
	@echo "$(GREEN)✓ Connection test completed$(NC)"

sync-production-channels:
	@echo "$(BLUE)📺 Syncing channels to production...$(NC)"
	@cd backend && php artisan sync:production --channels-only
	@echo "$(GREEN)✓ Channels synced$(NC)"

sync-production-programmes:
	@echo "$(BLUE)🎬 Syncing programmes to production...$(NC)"
	@cd backend && php artisan sync:production --programmes-only
	@echo "$(GREEN)✓ Programmes synced$(NC)"

# Automated HTTP sync (no SSH/Direct SQL needed)
sync-auto:
	@echo "$(BLUE)🔄 Running Automated Production Sync via HTTP...$(NC)"
	@cd backend && php artisan sync:production-http
	@echo "$(GREEN)✓ Automated sync completed$(NC)"

# Export SQL for manual upload
export-sql:
	@echo "$(BLUE)📤 Exporting database to SQL file...$(NC)"
	@cd backend && php artisan export:sql ../production_sync.sql
	@echo "$(GREEN)✓ SQL exported: production_sync.sql$(NC)"
	@echo "$(YELLOW)📋 Upload this file via Adminer:$(NC)"
	@echo "   1. Open Adminer in browser"
	@echo "   2. Select database"
	@echo "   3. Import → Choose file → production_sync.sql"
	@echo "   4. Execute"

# Upload SQL to production server (requires production mount)
upload-sql:
	@echo "$(BLUE)📤 Uploading SQL to production server...$(NC)"
	@cd backend && php artisan upload:sql
	@echo "$(GREEN)✓ Open the URL shown above in your browser!$(NC)"


.PHONY: download-images update-images

import:
	@echo "$(BLUE)📥 Import des données XML avec téléchargement d'images...$(NC)"
	@if [ ! -f "${XML_FILE}" ]; then \
		echo "$(RED)❌ Fichier XML non trouvé: ${XML_FILE}$(NC)"; \
		exit 1; \
	fi
	@# Check if requests is available for image downloading
	@if python3 -c "import requests" 2>/dev/null; then \
		echo "$(GREEN)✓ Requests module available - image download enabled$(NC)"; \
		python3 scripts/xml_to_sql.py ${XML_FILE} data/import_data.sql --download-images; \
	else \
		echo "$(YELLOW)⚠️  Requests module not available - skipping image download$(NC)"; \
		echo "$(YELLOW)  Install with: pip3 install requests$(NC)"; \
		python3 scripts/xml_to_sql.py ${XML_FILE} data/import_data.sql; \
	fi
	@echo "$(GREEN)✓ Données avec images : data/import_data.sql $(NC)"

# Keep standalone download targets for manual use
download-images:
	@echo "$(BLUE)📥 Téléchargement des images des programmes...$(NC)"
	@python3 scripts/download_images.py
	@echo "$(GREEN)✓ Images des programmes téléchargées$(NC)"

update-images:
	@echo "$(BLUE)🔄 Mise à jour des URLs d'images manquantes...$(NC)"
	@python3 scripts/download_images.py --placeholder-only
	@echo "$(GREEN)✓ URLs d'images mises à jour$(NC)"

install-deps:
	@echo "$(BLUE)📦 Installation des dépendances Python...$(NC)"
	@which pip3 > /dev/null && pip3 install requests || (echo "$(RED)❌ pip3 non disponible$(NC)" && exit 1)
	@echo "$(GREEN)✓ Dépendances installées$(NC)"
# Add to existing Makefile targets
.PHONY: push-prog download-source create-config

# Download XMLTV source
download-source:
	@echo "$(BLUE)📥 Downloading XMLTV source...$(NC)"
	@python3 scripts/xml_to_sql.py --download-source
	@echo "$(GREEN)✓ Source downloaded: data/xmltv_tnt.xml$(NC)"

# Create default configuration
create-config:
	@echo "$(BLUE)⚙️ Creating default configuration...$(NC)"
	@python3 scripts/xml_to_sql.py --create-config
	@echo "$(GREEN)✓ Configuration created: config/channels.json$(NC)"

# Push only program images to production
push-prog: check-prod-link
	@echo "$(YELLOW)🖼️  Pushing program images only...$(NC)"
	@if [ -d "./frontend/images/progs" ]; then \
		echo "$(BLUE)📁 Found program images directory$(NC)"; \
		du -hs ./frontend/images/progs/; \
		time rsync -avz --no-owner --no-group ./frontend/images/progs/ ./production/assets/images/progs/ \
			&& echo "$(GREEN)✓ Program images deployed$(NC)" \
			|| (echo "$(RED)❌ Failed to deploy program images$(NC)" && exit 1); \
	else \
		echo "$(YELLOW)⚠️  No program images directory found$(NC)"; \
	fi

# Enhanced import target that can download source
import-enhanced: download-source
	@echo "$(BLUE)📥 Import des données XML avec téléchargement d'images...$(NC)"
	@if [ ! -f "data/xmltv_tnt.xml" ]; then \
		echo "$(RED)❌ Fichier XML non trouvé: data/xmltv_tnt.xml$(NC)"; \
		exit 1; \
	fi
	@# Check if requests is available for image downloading
	@if python3 -c "import requests" 2>/dev/null; then \
		echo "$(GREEN)✓ Requests module available - image download enabled$(NC)"; \
		python3 scripts/xml_to_sql.py data/xmltv_tnt.xml data/import_data.sql --download-images; \
	else \
		echo "$(YELLOW)⚠️  Requests module not available - skipping image download$(NC)"; \
		echo "$(YELLOW)  Install with: pip3 install requests$(NC)"; \
		python3 scripts/xml_to_sql.py data/xmltv_tnt.xml data/import_data.sql; \
	fi
	@echo "$(GREEN)✓ Données importées avec images : data/import_data.sql $(NC)"

help:
	@echo "$(BLUE)📖 Commandes disponibles:$(NC)"
	@echo "  $(YELLOW)make setup$(NC)     		- Configure l'environnement"
	@echo "  $(YELLOW)make import$(NC)    		- Importe les données XML"
	@echo "  $(YELLOW)make import-enhanced$(NC)    	- Télécharge la source et importe les données"
	@echo "  $(YELLOW)make frontend$(NC)  		- Installe les dépendances Flutter"
	@echo "  $(YELLOW)make dev$(NC)       		- Lance le serveur de développement (Linux)"
	@echo "  $(YELLOW)make dev-web$(NC)   		- Lance le serveur de développement (Web)"
	@echo "  $(YELLOW)make deploy$(NC)    		- Construit et déploie l'application"
	@echo "  $(YELLOW)make push-prog$(NC)    		- Déploie uniquement les images des programmes"
	@echo "  $(YELLOW)make mount$(NC)     		- Monte le répertoire de production"
	@echo "  $(YELLOW)make umount$(NC)    		- Démont le répertoire de production"

	@echo "  $(YELLOW)make download-source$(NC)    	- Télécharge le fichier XMLTV source"
	@echo "  $(YELLOW)make create-config$(NC)    	- Crée le fichier de configuration des chaînes"

	@echo ""
	@echo "$(BLUE)🔄 Gestion de version:$(NC)"
	@echo "  $(YELLOW)make version$(NC)     		- Affiche la version actuelle"
	@echo "  $(YELLOW)make bump$(NC)        		- Incrémente la version patch (défaut)"
	@echo "  $(YELLOW)make bump-patch$(NC)  		- Incrémente la version patch"
	@echo "  $(YELLOW)make bump-minor$(NC)  		- Incrémente la version mineure"
	@echo "  $(YELLOW)make bump-major$(NC)  		- Incrémente la version majeure"
	@echo ""
	@echo "$(BLUE)📺 Commandes TV Data (Laravel):$(NC)"
	@echo "  $(YELLOW)make tv-update$(NC)     		- Mise à jour PRIME TIME (19h-23h, ~400 programmes)"
	@echo "  $(YELLOW)make tv-update-all$(NC)     	- Mise à jour TOUS les programmes (~1900)"
	@echo "  $(YELLOW)make tv-import$(NC)     		- Import PRIME TIME uniquement"
	@echo "  $(YELLOW)make tv-import-all$(NC)     	- Import TOUS les programmes"
	@echo "  $(YELLOW)make tv-import-with-images$(NC)	- Import PRIME TIME avec images"
	@echo "  $(YELLOW)make download-logos$(NC)     	- Télécharge les logos des chaînes"
	@echo "  $(YELLOW)make download-program-images$(NC)	- Télécharge les images des programmes"
	@echo ""
	@echo "$(BLUE)🔄 Production Sync:$(NC)"
	@echo "  $(YELLOW)make sync-via-adminer$(NC)     	- Export & Upload SQL (recommended)"
	@echo "  $(YELLOW)make export-sql$(NC)     		- Export SQL file only"
	@echo "  $(YELLOW)make upload-sql$(NC)     		- Upload SQL to production server"
	@echo "  $(YELLOW)make sync-production-test$(NC)     	- Test connexion base de données production"
	@echo "  $(YELLOW)make sync-production$(NC)     	- Sync complète vers production (SSH tunnel)"
	@echo "  $(YELLOW)make prod-logs-view$(NC)     	- View production logs"
	@echo "  $(YELLOW)make prod-logs-clear$(NC)     	- Clear production logs"
	@echo "  $(YELLOW)make prod-fix-db$(NC)     		- Fix production MySQL connection"
	@echo ""
	@echo "$(BLUE)🎛️  Backoffice (Production Web UI):$(NC)"
	@echo "  $(YELLOW)make backoffice-verify$(NC)		- Verify backoffice files (local)"
	@echo "  $(YELLOW)make push-backoffice$(NC)			- Deploy backoffice to ./production/"
	@echo "  $(YELLOW)make backoffice-test$(NC)		- Show test URLs"
	@echo "  $(YELLOW)make prod-deploy-backoffice$(NC)	- Show final deployment steps"
	@echo ""
	@echo "  $(BLUE)📋 Then in production, run:$(NC)"
	@echo "  $(YELLOW)bash /path/to/production/fixdb/deploy-backoffice.sh$(NC)"
	@echo ""
	@echo "$(BLUE)📱 Commandes Flutter:$(NC)"
	@echo "  $(YELLOW)make flutter-setup$(NC)     	- Installe les dépendances Flutter"
	@echo "  $(YELLOW)make flutter-run$(NC)       	- Lance l'app Flutter"
	@echo "  $(YELLOW)make flutter-build-android$(NC) 	- Build APK Android"
	@echo "  $(YELLOW)make flutter-build-web$(NC)     	- Build version web"
	@echo "  $(YELLOW)make flutter-build-all$(NC)     	- Build toutes les versions"
	@echo "  $(YELLOW)make flutter-clean$(NC)     	- Nettoie les builds Flutter"
	@echo ""
	@echo "$(BLUE)🔧 Utilitaires:$(NC)"
	@echo "  $(YELLOW)make menu$(NC)      		- 📺 Menu interactif Laravel (recommandé!)"
	@echo "  $(YELLOW)make clean$(NC)     		- Nettoie l'environnement"
	@echo "  $(YELLOW)make ingest$(NC)    		- Génère le digest du projet"
	@echo "  $(YELLOW)make help$(NC)      		- Affiche cette aide"
