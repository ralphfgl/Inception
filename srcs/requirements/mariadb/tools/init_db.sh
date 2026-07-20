#!/bin/bash
set -e

mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld

DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
DB_PASSWORD=$(cat /run/secrets/db_password)

FIRST_RUN=0
if [ ! -d "/var/lib/mysql/mysql" ]; then
    FIRST_RUN=1
    echo "[init_db] First run: initializing data directory..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql > /dev/null
    chown -R mysql:mysql /var/lib/mysql
fi

# Start mysqld temporarily, without networking, to run setup SQL
mysqld --user=mysql --skip-networking &
pid="$!"

echo "[init_db] Waiting for mysqld to be ready..."
for i in $(seq 1 30); do
    mysqladmin ping >/dev/null 2>&1 && break
    sleep 1
done

# On first run, root has no password yet, so connect without -p.
# On later runs, root already has a password, so use it.
if [ "$FIRST_RUN" -eq 1 ]; then
    MYSQL_ROOT_AUTH=(-u root)
else
    MYSQL_ROOT_AUTH=(-u root -p"${DB_ROOT_PASSWORD}")
fi

# These statements are idempotent and safe to run on every start,
# so the DB/user always exist even if a previous run left things
# in a partial or inconsistent state.
mysql "${MYSQL_ROOT_AUTH[@]}" <<-EOSQL
    CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
    CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
    ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
    GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
    FLUSH PRIVILEGES;
EOSQL

# Root password should only be set once, on first run.
if [ "$FIRST_RUN" -eq 1 ]; then
    mysql "${MYSQL_ROOT_AUTH[@]}" <<-EOSQL
        ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
        FLUSH PRIVILEGES;
EOSQL
fi

if ! kill -s TERM "$pid" || ! wait "$pid"; then
    echo "[init_db] MariaDB init process failed."
    exit 1
fi

echo "[init_db] Initialization complete. Starting mysqld..."
exec mysqld --user=mysql
