#!/bin/sh
set -e

until mariadb-admin ping -h"$WRITER_DB_HOST" -P"$WRITER_DB_PORT" -u"$WRITER_DB_USERNAME" -p"$WRITER_DB_PASSWORD" --skip-ssl --silent; do
    sleep 2
done

until mariadb-admin ping -h"$READER_DB_HOST" -P"$READER_DB_PORT" -u"$READER_DB_USERNAME" -p"$READER_DB_PASSWORD" --skip-ssl --silent; do
    sleep 2
done

if [ ! -d "vendor" ] || [ ! -f "composer.lock" ]; then
    composer install --no-interaction --prefer-dist --optimize-autoloader
fi

if [ -z "$APP_KEY" ] || [ "$APP_KEY" = "" ]; then
    php artisan key:generate --force
else
    sed -i "s|APP_KEY=.*|APP_KEY=$APP_KEY|" .env 2>/dev/null || true
fi

php artisan migrate --force --seed 2>&1 || true

exec php-fpm
