*This project has been created as part of the 42 curriculum by lleichtn.*

# Inception

## Description

Inception is a system administration project from the 42 curriculum.

The goal is to build a small, secure infrastructure using Docker containers inside a Virtual Machine.

The infrastructure includes:

- NGINX (HTTPS only, TLSv1.2 / TLSv1.3)
- WordPress (with PHP-FPM)
- MariaDB
- Docker named volumes for persistent storage
- A custom Docker bridge network

Each service runs in its own container.
All images are built manually using custom Dockerfiles.
No pre-built service images are used (except Alpine/Debian base images).

NGINX is the only public entrypoint and exposes only port 443.

Persistent data is stored in:

/home/lleichtn/data/

---

# Project Architecture

Client (Browser)
        ↓
NGINX (TLS termination)
        ↓
WordPress (PHP-FPM)
        ↓
MariaDB (Database)

---

# Instructions

## 1. Prerequisites

You must have:

Linux Virtual Machine  
Docker  
Docker Compose  
Make  

Verify installation:

docker --version  
docker compose version  
make --version  

---

## 2. Configure Environment Variables

Edit the environment file:

nano srcs/.env  

Make sure variables are correctly defined.

---

## 3. Configure Domain Name

Add the following line to your hosts file:

sudo nano /etc/hosts  

Add:

127.0.0.1 lleichtn.42.fr  

Save and exit.

---

## 4. Build and Launch the Project

From the root directory:

make  

This runs internally:

docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build  

---

## 5. Stop the Project

make down  

or manually:

docker compose -f srcs/docker-compose.yml down  

---

## 6. Clean Everything (Containers + Volumes + Images)

make fclean  

or manually:

docker compose -f srcs/docker-compose.yml down -v --rmi all  

---

## 7. Access the Website

Open in your browser:

https://lleichtn.42.fr  

Test via terminal:

curl -k https://lleichtn.42.fr  

Expected response:

HTTP/1.1 200 OK  

---

## 8. Access WordPress Admin Panel

Open:

https://lleichtn.42.fr/wp-admin  

Use credentials defined in:

srcs/.env  

---

# Data Persistence

Data is stored inside Docker named volumes.

Check volumes:

docker volume ls  

Inspect volume:

docker volume inspect <volume_name>  

Host storage path:

/home/lleichtn/data/  

Data remains even if containers are removed.

---

# Use of Docker

Docker allows lightweight containerization without running full virtual machines.

It provides:

- Service isolation
- Network segmentation
- Environment-based configuration
- Reproducible builds
- Resource efficiency

---

# Required Comparisons

## Virtual Machines vs Docker

Virtual Machines:
- Full operating system
- Heavy resource usage
- Hardware-level virtualization

Docker:
- Shares host kernel
- Lightweight
- Faster startup
- Process-level isolation

Docker is more efficient for microservice architecture.

---

## Secrets vs Environment Variables

Environment Variables:
- Stored in `.env`
- Easy to configure
- Visible inside container metadata

Docker Secrets:
- Secure storage mechanism
- Not exposed
- Recommended for sensitive production data

This project requires `.env` and may use Docker secrets for passwords.

---

## Docker Network vs Host Network

Docker Bridge Network:
- Isolated container communication
- Internal DNS resolution
- Secure architecture

Host Network:
- Shares host networking
- No isolation
- Forbidden in this project

---

## Docker Volumes vs Bind Mounts

Named Volumes:
- Managed by Docker
- Portable
- Required by subject

Bind Mounts:
- Direct host mapping
- Less portable
- Forbidden for database and WordPress data

This project uses Docker named volumes located in:

/home/lleichtn/data/

---

# Security Constraints Respected

- No latest tag
- No ready-made images
- No host network
- No --link
- No infinite loop entrypoints
- No tail -f hacks
- No passwords inside Dockerfiles
- Environment variables mandatory
- .env mandatory
- NGINX only public entrypoint
- Port 443 only
- TLSv1.2 / TLSv1.3 only

---

# Resources

Docker Documentation  
https://docs.docker.com/

Docker Compose  
https://docs.docker.com/compose/

NGINX  
https://nginx.org/en/docs/

MariaDB  
https://mariadb.org/documentation/

WordPress  
https://wordpress.org/support/

---

# AI Usage Disclosure

AI tools were used to:

- Clarify Docker best practices
- Assist with documentation structure
- Compare infrastructure concepts
- Review architecture decisions

All content was reviewed, tested, and fully understood before integration.
No AI-generated code was used without validation.

---

# Author

lleichtn  
42 Network
