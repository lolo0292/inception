#!/bin/sh
set -eu

DB_ROOT_PASSWORD="$(cat /run/secrets/db_root_password)"
DB_PASSWORD="$(cat /run/secrets/db_password)"

: "${MYSQL_DATABASE:?MYSQL_DATABASE missing}"
: "${MYSQL_USER:?MYSQL_USER missing}"

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld /var/lib/mysql

if [ ! -d "/var/lib/mysql/mysql" ]; then
  echo "[mariadb] Initializing database..."
  mariadb-install-db --user=mysql --datadir=/var/lib/mysql >/dev/null
fi

echo "[mariadb] Starting temporary server for provisioning..."
mysqld --user=mysql --datadir=/var/lib/mysql --bind-address=127.0.0.1 --skip-grant-tables --socket=/run/mysqld/mysqld.sock &
pid="$!"

i=0
until mariadb-admin ping --silent >/dev/null 2>&1; do
  i=$((i+1))
  [ "$i" -gt 60 ] && echo "[mariadb] startup timeout" && exit 1
  sleep 1
done

echo "[mariadb] Ensuring users/db..."
mariadb -uroot <<SQL
FLUSH PRIVILEGES;
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
SQL

mariadb-admin -uroot -p"${DB_ROOT_PASSWORD}" shutdown
wait "$pid" 2>/dev/null || true

echo "[mariadb] Starting MariaDB..."
exec mysqld --user=mysql --datadir=/var/lib/mysql --bind-address=0.0.0.0
