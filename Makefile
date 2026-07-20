NAME     = inception
DATA_DIR = /home/rfeghali/data
COMPOSE  = docker compose -f srcs/docker-compose.yml --env-file srcs/.env

all: setup up

setup:
	mkdir -p $(DATA_DIR)/wordpress
	mkdir -p $(DATA_DIR)/mariadb

up: setup
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

start:
	$(COMPOSE) start

stop:
	$(COMPOSE) stop

re: down all

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

clean: down
	docker system prune -af

fclean: clean
	sudo rm -rf $(DATA_DIR)

.PHONY: all setup up down start stop re logs ps clean fclean
