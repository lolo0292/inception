COMPOSE = docker compose -f srcs/docker-compose.yml --env-file srcs/.env

all: up

up:
	$(COMPOSE) up -d --build

down:
	$(COMPOSE) down

re: down up

clean:
	$(COMPOSE) down --rmi all --volumes --remove-orphans

fclean: clean
	@docker system prune -af --volumes || true

ps:
	$(COMPOSE) ps

logs:
	$(COMPOSE) logs -f
