NAME		= inception
 
DOCKER_COMPOSE	= docker compose
COMPOSE		= ./srcs/docker-compose.yml
ENV		= ./srcs/.env
 
include $(ENV)
export
 
# ─────────────────────────────────────────────
#  DEFAULT
# ─────────────────────────────────────────────
 cd inception
all: setup up
 
# ─────────────────────────────────────────────
#  SETUP
# ─────────────────────────────────────────────
 
setup:
	@echo "[*] Setting up data directories..."
	@sudo mkdir -p $(DATA_PATH)/wordpress
	@sudo mkdir -p $(DATA_PATH)/mariadb
# 	@sudo chown -R $(USER):$(USER) $(DATA_PATH)
	@sudo chmod -R 755 $(DATA_PATH)
	@echo "[+] Data directories ready at $(DATA_PATH)"
 
# ─────────────────────────────────────────────
#  CONTAINERS
# ─────────────────────────────────────────────
 
up:
	@echo "[*] Building and starting containers..."
	@$(DOCKER_COMPOSE) -f $(COMPOSE) --env-file $(ENV) up -d --build --remove-orphans
	@echo "[+] Containers started"
 
down:
	@echo "[*] Stopping and removing containers..."
	@$(DOCKER_COMPOSE) -f $(COMPOSE) --env-file $(ENV) down
	@echo "[+] Containers stopped"
 
stop:
	@echo "[*] Stopping containers (without removing)..."
	@$(DOCKER_COMPOSE) -f $(COMPOSE) --env-file $(ENV) stop
	@echo "[+] Containers stopped"
 
start:
	@echo "[*] Starting stopped containers..."
	@$(DOCKER_COMPOSE) -f $(COMPOSE) --env-file $(ENV) start
	@echo "[+] Containers started"
 
restart: down up
 
# ─────────────────────────────────────────────
#  LOGS
# ─────────────────────────────────────────────
 
logs:
	@$(DOCKER_COMPOSE) -f $(COMPOSE) --env-file $(ENV) logs -f
 
logs-nginx:
	@$(DOCKER_COMPOSE) -f $(COMPOSE) --env-file $(ENV) logs -f nginx
 
logs-wordpress:
	@$(DOCKER_COMPOSE) -f $(COMPOSE) --env-file $(ENV) logs -f wordpress
 
logs-mariadb:
	@$(DOCKER_COMPOSE) -f $(COMPOSE) --env-file $(ENV) logs -f mariadb
 
# ─────────────────────────────────────────────
#  STATUS / DEBUG
# ─────────────────────────────────────────────
 
status:
	@echo "=== Containers ==="
	@docker ps -a
	@echo ""
	@echo "=== Volumes ==="
	@docker volume ls
	@echo ""
	@echo "=== Networks ==="
	@docker network ls | grep inception || echo "Network 'inception' not found"
	@echo ""
	@echo "=== Data Directories ==="
	@if [ -d "$(DATA_PATH)" ]; then \
		ls -lah $(DATA_PATH); \
	else \
		echo "[-] Data directory not found: $(DATA_PATH)"; \
	fi
 
config:
	@echo "[*] Validating Docker Compose configuration..."
	@$(DOCKER_COMPOSE) -f $(COMPOSE) --env-file $(ENV) config

 
# ─────────────────────────────────────────────
#  CLEAN
# ─────────────────────────────────────────────
 
clean: down
	@echo "[*] Pruning unused Docker objects..."
	@docker system prune -af
	@echo "[+] Docker system cleaned"
 
fclean:
	@echo "[*] Cleaning ..."
	@$(DOCKER_COMPOSE) -f $(COMPOSE) --env-file $(ENV) down -v 2>/dev/null || true
	@docker rm -f nginx wordpress mariadb 2>/dev/null || true
	@docker volume rm wordpress_data mariadb_data 2>/dev/null || true
	@docker network rm inception 2>/dev/null || true
	@docker system prune -af --volumes
	@sudo rm -rf $(DATA_PATH)/wordpress $(DATA_PATH)/mariadb 2>/dev/null || true
 
re: fclean all
 
# ─────────────────────────────────────────────
 
.PHONY: all setup up down stop start restart \
        logs logs-nginx logs-wordpress logs-mariadb \
        status config \
        clean fclean re
