FROM node:18-alpine AS node-builder
WORKDIR /build
COPY src/package*.json ./
RUN npm ci
COPY src/ .
RUN npm run production

FROM php:8.1-fpm-alpine AS composer-builder
WORKDIR /build
COPY --from=composer:latest /usr/bin/composer /usr/local/bin/composer
RUN apk add --no-cache --virtual .build-deps \
    git \
    unzip \
    && docker-php-ext-install pdo_mysql
COPY src/composer.json src/composer.lock ./
RUN composer install \
    --no-dev \
    --no-scripts \
    --prefer-dist \
    --no-interaction \
    --optimize-autoloader
RUN apk del .build-deps

FROM php:8.1-fpm-alpine
RUN apk add --no-cache \
    mariadb-client \
    libpng \
    libjpeg-turbo \
    freetype \
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    oniguruma-dev \
    libxml2-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    pdo_mysql \
    mbstring \
    exif \
    pcntl \
    bcmath \
    gd \
    xml \
    && apk del --no-cache libpng-dev libjpeg-turbo-dev freetype-dev oniguruma-dev libxml2-dev
WORKDIR /var/www
COPY --from=composer-builder /build/vendor /var/www/vendor
COPY src/ /var/www/
COPY --from=node-builder /build/public/js /var/www/public/js
COPY --from=node-builder /build/public/css /var/www/public/css
COPY --from=node-builder /build/public/mix-manifest.json /var/www/public/mix-manifest.json
COPY docker/php-fpm/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh
COPY docker/php-fpm/php-fpm.conf /usr/local/etc/php-fpm.d/zzz-custom.conf
RUN echo "APP_NAME=Laravel" > /var/www/.env && \
    echo "APP_ENV=local" >> /var/www/.env && \
    echo "APP_DEBUG=true" >> /var/www/.env && \
    echo "APP_URL=http://localhost" >> /var/www/.env && \
    echo "LOG_CHANNEL=stack" >> /var/www/.env && \
    echo "LOG_LEVEL=debug" >> /var/www/.env && \
    echo "BROADCAST_DRIVER=log" >> /var/www/.env && \
    echo "CACHE_DRIVER=file" >> /var/www/.env && \
    echo "FILESYSTEM_DISK=local" >> /var/www/.env && \
    echo "QUEUE_CONNECTION=sync" >> /var/www/.env && \
    echo "SESSION_DRIVER=file" >> /var/www/.env && \
    echo "SESSION_LIFETIME=120" >> /var/www/.env && \
    chown www-data:www-data /var/www/.env
RUN chown -R www-data:www-data /var/www \
    && chmod -R 755 /var/www/storage /var/www/bootstrap/cache

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
