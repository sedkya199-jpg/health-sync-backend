# 1. استخدام نسخة PHP مع Apache
FROM php:8.2-apache

# 2. تثبيت المكتبات اللازمة لنظام التشغيل ولـ Laravel
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    git \
    curl

# 3. تثبيت إضافات PHP الضرورية (pdo_mysql, mbstring, إلخ)
RUN docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd

# 4. تفعيل خاصية الـ Rewrite في Apache لعمل الروابط (Routes)
RUN a2enmod rewrite

# 5. تحديد مجلد العمل داخل السيرفر
WORKDIR /var/www/html

# 6. ضبط الـ Document Root ليشير لمجلد public
ENV APACHE_DOCUMENT_ROOT /var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/conf-available/docker-php.conf!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf

# 7. نسخ ملفات المشروع بالكامل (تأكدي من وجود مسافة واحدة بين النقطتين)
COPY . .

# 8. تثبيت Composer وتحميل المكتبات (Dependencies)
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
RUN composer install --no-interaction --optimize-autoloader --no-dev

# 9. إعطاء الصلاحيات اللازمة لمجلدات التخزين والكاش
RUN chown -R www-data:www-data storage bootstrap/cache

# 10. فتح المنفذ 80
EXPOSE 80


