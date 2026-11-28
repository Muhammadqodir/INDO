#!/bin/sh
# Prepares the storage volume, migrates, ensures the first admin exists,
# then starts Apache.
set -e
cd /var/www/html

mkdir -p storage/app/private storage/framework/cache/data storage/framework/sessions \
         storage/framework/views storage/logs "$(dirname "$DB_DATABASE")"
[ -f "$DB_DATABASE" ] || touch "$DB_DATABASE"

php artisan config:cache
php artisan route:cache
php artisan migrate --force
# Creates the admin from ADMIN_LOGIN / ADMIN_PASSWORD if it doesn't exist yet.
php artisan db:seed --force

chown -R www-data:www-data storage bootstrap/cache

exec "$@"
