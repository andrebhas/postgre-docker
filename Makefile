.PHONY: help setup up down rebuild logs ps clean psql backup restore

-include .env
export

help: ## Show this help
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

setup: ## Initial setup: create .env if missing, and start database
	@if [ ! -f .env ]; then cp .env.example .env; echo "Created .env from .env.example. Please review and run make setup again if you need to adjust credentials."; fi
	@echo "Starting PostgreSQL container..."
	@docker compose up -d
	@echo ""
	@echo "====================================================================="
	@echo "✅ PostgreSQL Setup Completed Successfully!"
	@echo "====================================================================="
	@echo "Host       : localhost"
	@awk -F= '/^POSTGRES_PORT/ {print "Port       : " $$2}' .env
	@awk -F= '/^POSTGRES_DB/ {print "Database   : " $$2}' .env
	@awk -F= '/^POSTGRES_USER/ {print "User       : " $$2}' .env
	@awk -F= '/^POSTGRES_PASSWORD/ {print "Password   : " $$2}' .env
	@echo "---------------------------------------------------------------------"
	@echo "Connection URL:"
	@echo "postgresql://$$(awk -F= '/^POSTGRES_USER/ {print $$2}' .env):$$(awk -F= '/^POSTGRES_PASSWORD/ {print $$2}' .env)@localhost:$$(awk -F= '/^POSTGRES_PORT/ {print $$2}' .env)/$$(awk -F= '/^POSTGRES_DB/ {print $$2}' .env)"
	@echo "====================================================================="

up: ## Start PostgreSQL container (detached mode)
	docker compose up -d

rebuild: ## Recreate container to apply the latest .env changes
	docker compose up -d --force-recreate

down: ## Stop and remove PostgreSQL container
	docker compose down

logs: ## View PostgreSQL logs
	docker compose logs -f postgres

ps: ## List running containers
	docker compose ps

clean: down ## Stop container and remove volumes (WARNING: deletes all data!)
	docker compose down -v

psql: ## Access PostgreSQL shell inside the container
	docker compose exec postgres psql -U $${POSTGRES_USER} -d $${POSTGRES_DB}

backup: ## Backup the database to the backups/ folder
	@mkdir -p backups
	@$(eval FILE := backups/backup_$(shell date +%Y%m%d_%H%M%S).sql)
	docker compose exec postgres pg_dump -U $${POSTGRES_USER} $${POSTGRES_DB} > $(FILE)
	@echo "Backup saved to $(FILE)"

restore: ## Restore the database from a backup file (Usage: make restore FILE=backups/filename.sql)
	@if [ -z "$(FILE)" ]; then \
		echo "❌ Error: Please specify the backup file to restore."; \
		echo "💡 Usage: make restore FILE=backups/your_backup_file.sql"; \
		echo "📁 Available backups in backups/ folder:"; \
		ls -1 backups/ 2>/dev/null || echo "No backups found."; \
		exit 1; \
	fi
	cat $(FILE) | docker compose exec -T postgres psql -U $${POSTGRES_USER} -d $${POSTGRES_DB}
	@echo "✅ Database restored from $(FILE)"
