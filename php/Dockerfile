# Stage 1: Build frontend Vite assets reproducibly from lockfile
FROM composer:2 AS asset-vendor

WORKDIR /app
COPY src/composer.json src/composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader \
    --prefer-dist --no-interaction --ignore-platform-reqs
FROM node:22-alpine AS assets-builder
WORKDIR /app
COPY src/package.json src/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY src/vite.config.js src/tailwind.config.js src/postcss.config.js ./
COPY src/resources ./resources
COPY src/public ./public
COPY --from=asset-vendor /app/vendor ./vendor
RUN npm run build

# Stage 2: Production PHP-FPM image
FROM php:8.3-fpm

ENV TZ="Asia/Jakarta"
ENV COMPOSER_ALLOW_SUPERUSER=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    unzip \
    cron \
    netcat-openbsd \
    libicu-dev \
    libzip-dev \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libwebp-dev \
    libonig-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" \
        pdo_mysql \
        exif \
        pcntl \
        intl \
        zip \
        bcmath \
        gd \
        opcache \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# Install production PHP dependencies first for better layer caching
COPY src/composer.json src/composer.lock ./
RUN composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader --no-scripts

# Copy application source and compiled Vite assets
COPY src/ ./
COPY --from=assets-builder /app/public/build ./public/build

# Regenerate optimized autoloader without dev dependencies and ensure storage symlink
RUN composer dump-autoload --optimize --no-dev --no-scripts \
    && mkdir -p storage/app/private storage/app/public storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
    && rm -rf public/storage \
    && ln -s /var/www/html/storage/app/public public/storage \
    && chown -R www-data:www-data storage bootstrap/cache \
    && chmod -R 775 storage bootstrap/cache

# Laravel Scheduler (Cron)
RUN echo "* * * * * www-data /usr/local/bin/php /var/www/html/artisan schedule:run >> /dev/null 2>&1" > /etc/cron.d/laravel-scheduler \
    && chmod 0644 /etc/cron.d/laravel-scheduler

# PHP & PHP-FPM production configuration
COPY php/local.ini /usr/local/etc/php/conf.d/local.ini
COPY php/www.conf /usr/local/etc/php-fpm.d/www.conf

COPY php/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

ENTRYPOINT ["docker-entrypoint.sh"]
EXPOSE 9000

CMD ["php-fpm", "-F"]
