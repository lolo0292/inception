# USER DOCUMENTATION

This document explains how an end user or administrator can use and manage the Inception infrastructure.

------------------------------------------------------------
1. SERVICES PROVIDED BY THE STACK
------------------------------------------------------------

The infrastructure provides the following services:

1) NGINX
- Reverse proxy
- HTTPS only (port 443)
- TLSv1.2 and TLSv1.3 only
- Only public entrypoint

2) WordPress + PHP-FPM
- CMS
- Internal service
- Connected to MariaDB

3) MariaDB
- Database server
- Stores WordPress data
- Not accessible from outside Docker network

4) Docker Network
- Custom bridge network
- Allows internal container communication
- Isolates services from host

5) Named Volumes (Persistent Storage)

Stored on host at:

/home/<login>/data/

Contains:
- WordPress database data
- WordPress website files

------------------------------------------------------------
2. START THE PROJECT
------------------------------------------------------------

From project root directory:

make

OR

make up

This will:
- Build images
- Create network
- Create volumes
- Start containers

Manual equivalent:

docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build

------------------------------------------------------------
3. STOP THE PROJECT
------------------------------------------------------------

Stop containers:

make down

OR

docker compose -f srcs/docker-compose.yml down

------------------------------------------------------------
4. FULL CLEAN (REMOVE EVERYTHING)
------------------------------------------------------------

make fclean

OR

docker compose -f srcs/docker-compose.yml down -v --rmi all

WARNING:
This deletes containers, images, and volumes.
All data will be erased.

------------------------------------------------------------
5. ACCESS THE WEBSITE
------------------------------------------------------------

Open in browser:

https://<login>.42.fr

IMPORTANT:
Add this to /etc/hosts:

sudo nano /etc/hosts

Add:

127.0.0.1 <login>.42.fr

Test with:

curl -k https://<login>.42.fr

Expected:

HTTP/1.1 200 OK

------------------------------------------------------------
6. ACCESS WORDPRESS ADMIN PANEL
------------------------------------------------------------

https://<login>.42.fr/wp-admin

Use credentials defined in:

srcs/.env

Example:

WP_ADMIN_USER=wpmanager
WP_ADMIN_PASSWORD=strongpassword

IMPORTANT:
Admin username must NOT contain:
admin / Admin / administrator

------------------------------------------------------------
7. LOCATE AND MANAGE CREDENTIALS
------------------------------------------------------------

Credentials are stored in:

srcs/.env

To edit:

nano srcs/.env

After modifying credentials:

make re

OR

docker compose -f srcs/docker-compose.yml down
docker compose -f srcs/docker-compose.yml up -d --build

If database already exists, you may need:

make fclean

------------------------------------------------------------
8. CHECK THAT SERVICES ARE RUNNING
------------------------------------------------------------

Check containers:

docker ps

You should see:
nginx
wordpress
mariadb

------------------------------------------------------------

Check logs:

docker logs nginx
docker logs wordpress
docker logs mariadb

------------------------------------------------------------

Check network:

docker network ls

------------------------------------------------------------

Check volumes:

docker volume ls

------------------------------------------------------------

Check TLS:

openssl s_client -connect <login>.42.fr:443

Should show:
TLSv1.2 or TLSv1.3

------------------------------------------------------------
9. VERIFY DATA PERSISTENCE
------------------------------------------------------------

Check host storage:

ls -l /home/<login>/data/

Stop containers:

make down

Start again:

make

Data should still be present.

------------------------------------------------------------
10. RESTART A SINGLE CONTAINER
------------------------------------------------------------

docker restart nginx
docker restart wordpress
docker restart mariadb

------------------------------------------------------------
11. ENTER A CONTAINER
------------------------------------------------------------

docker exec -it nginx sh
docker exec -it wordpress sh
docker exec -it mariadb sh
