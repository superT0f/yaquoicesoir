.PHONY: all setup backend frontend import clean help deploy mount umount ingest flutter-setup flutter-run flutter-build-android flutter-build-web flutter-build-all

# Colors for better output
YELLOW=\033[1;33m
GREEN=\033[1;32m
RED=\033[1;31m
BLUE=\033[1;34m
NC=\033[0m

# Config
DB_NAME=yaquoicesoir
XML_FILE=data/xmltv_fr.xml
FLUTTER_DIR=frontend

all: setup backend frontend

setup:
	@echo "$(BLUE)🚀 Initialisation du projet...$(NC)"
	@which mysql > /dev/null || (echo "$(RED)❌ MySQL n'est pas installé$(NC)" && exit 1)
	@which node > /dev/null || (echo "$(RED)❌ Node.js n'est pas installé$(NC)" && exit 1)
	@which flutter > /dev/null || (echo "$(RED)❌ Flutter n'est pas installé$(NC)" && exit 1)
	@echo "$(GREEN)✓ Environnement vérifié$(NC)"

backend:
	@echo "$(BLUE)📡 Configuration du backend...$(NC)"
	@sudo mysql -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME}" 2>/dev/null || true
	@sudo mysql ${DB_NAME} < backend/sql/schema.sql
	@echo "$(GREEN)✓ Backend configuré$(NC)"

import:
	@echo "$(BLUE)📥 Import des données XML...$(NC)"
	@if [ ! -f "${XML_FILE}" ]; then \
		echo "$(RED)❌ Fichier XML non trouvé: ${XML_FILE}$(NC)"; \
		exit 1; \
	fi
	@python3 scripts/xml_to_sql.py ${XML_FILE} backend/sql/import_data.sql
	@sudo mysql ${DB_NAME} < backend/sql/import_data.sql
	@echo "$(GREEN)✓ Données importées$(NC)"

frontend:
	@echo "$(BLUE)🎨 Installation des dépendances frontend...$(NC)"
	@cd frontend && npm install --silent
	@echo "$(GREEN)✓ Dépendances frontend installées$(NC)"

dev:
	@echo "$(BLUE)🔧 Lancement du serveur de développement...$(NC)"
	@cd frontend && npm run dev

deploy: flutter-build-web push
	@echo "$(GREEN)✅ Déploiement terminé$(NC)"

push: check-prod-link
	
	@echo "$(YELLOW)⬆️  Pushing frontend content...$(NC)"
	@du -hs ./frontend/build/web/*
	@time rsync -avz --no-owner --no-group ./frontend/build/web/ ./production/ \
		&& echo "$(GREEN)✓ Frontend déployé$(NC)" \
		|| (echo "$(RED)❌ Échec du déploiement frontend$(NC)" && exit 1)
	@echo "$(YELLOW)⬆️  Pushing backend content...$(NC)"
	@du -hs ./backend/api/ ./backend/config/
	@echo "$(YELLOW) to production...$(NC)"
	@time rsync -avz --no-owner --no-group ./backend/ ./production/ \
		&& echo "$(GREEN)✓ Backend déployé$(NC)" \
		|| (echo "$(RED)❌ Échec du déploiement backend$(NC)" && exit 1)
	
check-prod-link:
	@echo "$(YELLOW)🔍 Vérification des sources de production...$(NC)"
	@if [ ! -d "./production" ]; then \
		echo "$(RED)❌ Le dossier production n'existe pas. Exécutez 'make mount' d'abord.$(NC)"; \
		exit 1; \
	fi
	@if grep -q "content=\"yaquoicesoir\"" ./production/index.html 2>/dev/null; then \
		echo "$(GREEN)✓ Sources de production valides$(NC)"; \
	else \
		echo "$(RED)❌ Sources de production invalides$(NC)"; \
		exit 1; \
	fi

mount:
	@echo "$(YELLOW)⛰️  Montage du répertoire de production...$(NC)"
	@mkdir -p ./production
	@if [ -z "${G_LOGIN}" ] || [ -z "${G_HOST}" ] || [ -z "${G_PASSWD}" ]; then \
		echo "$(RED)❌ Variables d'environnement manquantes: G_LOGIN, G_HOST, G_PASSWD$(NC)"; \
		exit 1; \
	fi
	@echo "${G_PASSWD}" | sshfs ${G_LOGIN}@${G_HOST}:/vhosts/yaquoicesoir.prigent.site/htdocs/ \
	./production -o password_stdin && \
	echo "$(GREEN)✓ Répertoire monté$(NC)" || \
	(echo "$(RED)❌ Échec du montage$(NC)" && exit 1)

umount:
	@echo "$(YELLOW)⬇️  Démontage du répertoire...$(NC)"
	@if mountpoint -q ./production; then \
		umount ./production && echo "$(GREEN)✓ Répertoire démonté$(NC)"; \
	else \
		echo "$(YELLOW)⚠️  Le répertoire n'est pas monté$(NC)"; \
	fi
	@rmdir ./production 2>/dev/null || true

ingest:
	@echo "$(YELLOW)📥 Génération du digest...$(NC)"
	@gitingest . -e build -e production -e node_modules -e .git -e .vscode \
	-e logs -e src/.env -e frontend/vuejs/node_modules -e frontend/vuejs/dist \
	-e backend/sql/import_data.sql -e data/ -e frontend/vuejs/package-lock.json \
	-e frontend/android -e frontend/linux -e frontend/build \
	-e frontend/windows -e frontend/web -e frontend/.dart_tool
	@echo "$(GREEN)✓ Digest généré$(NC)"
	@ls -lh digest.txt

# Commandes Flutter améliorées
flutter-setup:
	@echo "$(BLUE)🔄 Configuration de Flutter...$(NC)"
	@cd ${FLUTTER_DIR} && flutter pub get
	@echo "$(GREEN)✓ Flutter configuré$(NC)"

run:flutter-run
flutter-run:
	@echo "$(BLUE)🚀 Lancement de l'application Flutter...$(NC)"
	@if [ -f "${FLUTTER_DIR}/libx11fix.so" ]; then \
		cd ${FLUTTER_DIR} && LD_PRELOAD=./libx11fix.so flutter run; \
	else \
		cd ${FLUTTER_DIR} && flutter run; \
	fi

flutter-build-android:
	@echo "$(BLUE)📱 Construction de l'APK Android...$(NC)"
	@cd ${FLUTTER_DIR} && flutter clean && flutter pub get && flutter build apk --release
	@echo "$(GREEN)✓ APK Android construit: ${FLUTTER_DIR}/build/app/outputs/flutter-apk/app-release.apk$(NC)"

flutter-build-web:
	@echo "$(BLUE)🌐 Construction de la version web...$(NC)"
	@cd ${FLUTTER_DIR} && flutter build web --release
	@echo "$(GREEN)✓ Version web construite: ${FLUTTER_DIR}/build/web/$(NC)"

flutter-build-all: flutter-build-android flutter-build-web
	@echo "$(GREEN)✅ Toutes les versions construites$(NC)"

flutter-clean:
	@echo "$(YELLOW)🧹 Nettoyage des builds Flutter...$(NC)"
	@cd ${FLUTTER_DIR} && flutter clean
	@echo "$(GREEN)✓ Nettoyage terminé$(NC)"

clean:
	@echo "$(YELLOW)🧹 Nettoyage de l'environnement...$(NC)"
	@rm -f backend/sql/import_data.sql
	@cd frontend && rm -rf node_modules dist
	@cd ${FLUTTER_DIR} && flutter clean
	@echo "$(GREEN)✓ Environnement nettoyé$(NC)"

help:
	@echo "$(BLUE)📖 Commandes disponibles:$(NC)"
	@echo "  $(YELLOW)make setup$(NC)     		- Configure l'environnement"
	@echo "  $(YELLOW)make backend$(NC)   		- Initialise la base de données"
	@echo "  $(YELLOW)make import$(NC)    		- Importe les données XML"
	@echo "  $(YELLOW)make frontend$(NC)  		- Installe les dépendances Vue.js"
	@echo "  $(YELLOW)make dev$(NC)       		- Lance le serveur de développement"
	@echo "  $(YELLOW)make deploy$(NC)    		- Construit et déploie l'application"
	@echo "  $(YELLOW)make mount$(NC)     		- Monte le répertoire de production"
	@echo "  $(YELLOW)make umount$(NC)    		- Démont le répertoire de production"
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
	@echo "  $(YELLOW)make clean$(NC)     		- Nettoie l'environnement"
	@echo "  $(YELLOW)make ingest$(NC)    		- Génère le digest du projet"
	@echo "  $(YELLOW)make help$(NC)      		- Affiche cette aide"