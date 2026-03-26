# DEVELOPER DOCUMENTATION

This document explains how to set up, build, manage, and understand the Inception infrastructure from scratch.

------------------------------------------------------------
1. PREREQUISITES
------------------------------------------------------------

You must have:

- Linux VM
- Docker
- Docker Compose
- Make

Install Docker (Debian/Ubuntu):

sudo apt update
sudo apt install docker.io docker-compose-plugin -y

Enable Docker:

sudo systemctl enable docker
sudo systemctl start docker

Verify installation:

docker --version
docker compose version
make --version

------------------------------------------------------------
2. CLONE THE PROJECT
------------------------------------------------------------

git clone <repository_url>
cd inception

------------------------------------------------------------
3. CONFIGURE ENVIRONMENT VARIABLES
------------------------------------------------------------

Edit:

nano srcs/.env

Example:

DOMAIN_NAME=<login>.42.fr

MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser
MYSQL_PASSWORD=strongpassword
MYSQL_ROOT_PASSWORD=rootpassword

WP_ADMIN_USER=wpmanager
WP_ADMIN_PASSWORD=adminpassword
WP_ADMIN_EMAIL=admin@example.com

Save file.

------------------------------------------------------------
4. CONFIGURE /etc/hosts
------------------------------------------------------------

sudo nano /etc/hosts

Add:

127.0.0.1 <login>.42.fr

------------------------------------------------------------
5. BUILD AND LAUNCH
------------------------------------------------------------

Using Makefile:

make

Equivalent manual command:

docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build

------------------------------------------------------------
6. REBUILD ONLY
------------------------------------------------------------

docker compose -f srcs/docker-compose.yml build

------------------------------------------------------------
7. STOP PROJECT
------------------------------------------------------------

docker compose -f srcs/docker-compose.yml down

------------------------------------------------------------
8. REMOVE VOLUMES
------------------------------------------------------------

docker compose -f srcs/docker-compose.yml down -v

------------------------------------------------------------
9. MANAGE CONTAINERS
------------------------------------------------------------

List containers:

docker ps

Stop container:

docker stop nginx

Start container:

docker start nginx

Restart container:

docker restart nginx

Remove container:

docker rm nginx

------------------------------------------------------------
10. MANAGE VOLUMES
------------------------------------------------------------

List volumes:

docker volume ls

Inspect volume:

docker volume inspect <volume_name>

Remove volume:

docker volume rm <volume_name>

Host storage path:

/home/<login>/data/

------------------------------------------------------------
11. MANAGE NETWORK
------------------------------------------------------------

List networks:

docker network ls

Inspect network:

docker network inspect <network_name>

------------------------------------------------------------
12. DATA PERSISTENCE
------------------------------------------------------------

WordPress data volume
MariaDB data volume

Stored at:

/home/<login>/data/

Even if containers are deleted, data remains.

Delete volume to reset database.

------------------------------------------------------------
13. DEBUGGING
------------------------------------------------------------

View logs:

docker logs nginx
docker logs wordpress
docker logs mariadb

Follow logs live:

docker logs -f nginx

Enter container:

docker exec -it nginx sh

Test database connection from wordpress container:

docker exec -it wordpress sh
ping mariadb

------------------------------------------------------------
14. CHECK TLS VERSION
------------------------------------------------------------

openssl s_client -connect <login>.42.fr:443

Must show:
TLSv1.2 or TLSv1.3

------------------------------------------------------------
15. SUBJECT RULES RESPECTED
------------------------------------------------------------

- No latest tag
- No ready-made images
- No host network
- No --link
- No infinite loop
- No tail -f hack
- Restart policies enabled
- Environment variables mandatory
- .env mandatory
- NGINX only public entrypoint
- Port 443 only
