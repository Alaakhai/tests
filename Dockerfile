FROM php:8.2-fpm

# تثبيت المتطلبات
RUN apt-get update && apt-get install -y \
    git curl zip unzip libzip-dev \
    libpng-dev libonig-dev libxml2-dev \
    sqlite3 \
    && docker-php-ext-install \
        pdo_mysql \
        pdo_sqlite \
        mbstring \
        exif \
        pcntl \
        bcmath \
        gd \
        zip

# تثبيت Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# مجلد العمل
WORKDIR /var/www

# نسخ المشروع
COPY . .

# تثبيت الحزم بدون سكربتات
RUN composer install --no-dev --optimize-autoloader --no-scripts

# صلاحيات Laravel
RUN mkdir -p storage bootstrap/cache database \
    && touch database/database.sqlite \
    && chmod -R 777 storage bootstrap/cache database

# تشغيل Laravel (الأوامر الصحيحة داخل shell)
CMD sh -c "php artisan migrate --force || true && \
php artisan config:clear && \
php artisan cache:clear && \
php artisan route:clear && \
php artisan view:clear && \
php -S 0.0.0.0:${PORT} -t public"

EXPOSE 10000
