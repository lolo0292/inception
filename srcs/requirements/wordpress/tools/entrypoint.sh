#!/bin/sh
set -eu

DB_PASSWORD="$(cat /run/secrets/db_password)"
WP_ADMIN_PASSWORD="$(cat /run/secrets/wp_admin_password)"
WP_USER_PASSWORD="$(cat /run/secrets/wp_user_password)"

: "${MYSQL_DATABASE:?MYSQL_DATABASE missing}"
: "${MYSQL_USER:?MYSQL_USER missing}"
: "${DOMAIN_NAME:?DOMAIN_NAME missing}"
: "${WP_TITLE:?WP_TITLE missing}"
: "${WP_ADMIN_USER:?WP_ADMIN_USER missing}"
: "${WP_ADMIN_EMAIL:?WP_ADMIN_EMAIL missing}"
: "${WP_USER:?WP_USER missing}"
: "${WP_USER_EMAIL:?WP_USER_EMAIL missing}"

# Wait for MariaDB
echo "[wordpress] Waiting for MariaDB..."
i=0
until mariadb -hmariadb -u"$MYSQL_USER" -p"$DB_PASSWORD" -e "SELECT 1;" >/dev/null 2>&1; do
  i=$((i+1))
  [ "$i" -gt 60 ] && echo "[wordpress] MariaDB timeout" && exit 1
  sleep 1
done

# Install WordPress if not installed
if [ ! -f /var/www/html/wp-config.php ]; then
  echo "[wordpress] Downloading WordPress..."
  wp core download --allow-root

  echo "[wordpress] Creating wp-config.php..."
  wp config create --allow-root \
    --dbname="$MYSQL_DATABASE" \
    --dbuser="$MYSQL_USER" \
    --dbpass="$DB_PASSWORD" \
    --dbhost="mariadb:3306"

  echo "[wordpress] Installing WordPress..."
  wp core install --allow-root \
    --url="https://$DOMAIN_NAME" \
    --title="$WP_TITLE" \
    --admin_user="$WP_ADMIN_USER" \
    --admin_password="$WP_ADMIN_PASSWORD" \
    --admin_email="$WP_ADMIN_EMAIL" \
    --skip-email

  echo "[wordpress] Creating second user..."
  wp user create --allow-root \
    "$WP_USER" "$WP_USER_EMAIL" \
    --user_pass="$WP_USER_PASSWORD" \
    --role=author
fi

mkdir -p /run/php
chown -R www-data:www-data /var/www/html /run/php

echo "[wordpress] Starting php-fpm..."
exec php-fpm8.2 -F
