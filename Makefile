.PHONY: all setup backend frontend import clean help

DB_NAME=yaquoicesoir
XML_FILE=data/xmltv_fr.xml

all: setup backend frontend

backend:
	@echo "Configuration du backend..."
	sudo mysql ${DB_NAME} < backend/sql/schema.sql

import:
	@echo "XML import from xmltv"
	python3 scripts/xml_to_sql.py ${XML_FILE} backend/sql/import_data.sql
	sudo mysql ${DB_NAME} < backend/sql/import_data.sql

frontend:
	cd frontend && npm install

dev:
	cd frontend && npm run dev
prod:
	cd frontend && npm run build
clean:
	@echo "Nettoyage..."
check-prod-link:
	@echo "$(YELLOW)🔍 Checking production link...$(NC)"
	@grep "<title>YaQuoiCeSoir</title>" ./production/index.html \
		&& echo "$(GREEN)✓ OK - Valid production sources$(NC)" \
		|| echo "$(RED)❌ Not a valid production sources$(NC)"
push: check-prod-link
	@echo "$(YELLOW)⬆️ Pushing content : $(NC)"
	@du -hs ./frontend/dist/* ./backend/api/ ./backend/config/
	@echo "$(YELLOW) to Gandi ...$(NC)"
	@time rsync -avz --no-owner --no-group ./frontend/dist/* ./backend/api/ ./backend/config/ ./production/ \
		&& echo "$(GREEN)✓ Pushed to Gandi$(NC)" \
		|| echo "$(RED)❌ Failed to push to Gandi$(NC)"

mount:
	@echo "$(YELLOW)⛰️ Mounting Gandi to ./production...$(NC)"
	@mkdir ./production || (echo "$(YELLOW)./production already exists$(NC)" ; exit 1)
	
	@if [ -z "${G_LOGIN}" ] || [ -z "${G_HOST}" ] || [ -z "${G_PASSWD}" ]; then \
		echo "$(RED)❌ Please set G_LOGIN, G_HOST, and G_PASSWD environment variables$(NC)"; \
		exit 1; \
	fi
	@echo ${G_PASSWD} | sshfs ${G_LOGIN}@${G_HOST}:/vhosts/yaquoicesoir.prigent.site/htdocs/ \
	./production -o password_stdin && \
	echo "$(GREEN)✓ Gandi mounted to ./production$(NC)" || \
	echo "$(RED)❌ Failed to mount Gandi$(NC)"
umount:
	@echo "$(YELLOW)⬇️ Unmounting Gandi...$(NC)"
	umount ./production && echo "$(GREEN)✓ Gandi unmounted$(NC)" || echo "$(YELLOW)⚠️  Failed to unmount Gandi (maybe already unmounted?)$(NC)"
	@rmdir ./production 2>/dev/null || true
ingest:
	@echo "$(YELLOW)📥 Ingesting content...$(NC)"
	gitingest . -e build -e production -e node_modules -e .git -e .vscode \
	-e logs -e src/.env -e frontend/node_modules -e frontend/dist \
	-e backend/sql/import_data.sql -e data/ -e frontend/package-lock.json
	@echo "$(GREEN)✓ Content ingested$(NC)"
	@ls -lh digest.txt
help:
	@echo "Commandes disponibles:"
	@echo "  make setup     - Configure la base de données"
	@echo "  make backend   - Initialise le schéma de la base"
	@echo "  make import    - Importe les données XML dans la base"
	@echo "  make frontend  - Installe les dépendances Vue.js"
	@echo "  make dev       - Lance le serveur de développement"
	@echo "  make all       - Execute setup, backend et frontend"
	@echo "  make clean     - Nettoie l'environnement"