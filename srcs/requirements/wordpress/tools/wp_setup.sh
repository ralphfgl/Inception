#!/bin/bash
set -e

WP_PATH="/var/www/wordpress"

if [ ! -f "$WP_PATH/wp-config.php" ]; then
    echo "[wp_setup] First run: configuring WordPress..."

    DB_PASSWORD=$(cat /run/secrets/db_password)
    # credentials secret exports WP_ADMIN_PASSWORD and WP_USER_PASSWORD
    . /run/secrets/credentials

    cd "$WP_PATH"

    wp config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --allow-root

    echo "[wp_setup] Waiting for MariaDB to be reachable..."
    until wp db check --allow-root >/dev/null 2>&1; do
        sleep 1
    done

    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --allow-root

    wp user create "${WP_USER}" "${WP_USER_EMAIL}" \
        --role=author \
        --user_pass="${WP_USER_PASSWORD}" \
        --allow-root

    chown -R www-data:www-data "$WP_PATH"
    echo "[wp_setup] WordPress configured."
fi

echo "[wp_setup] Starting php-fpm..."
exec php-fpm8.2 -F
