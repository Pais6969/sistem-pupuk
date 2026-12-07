FROM php:8.2-apache

# Ekstensi PDO MySQL + mod_rewrite untuk URL bersih (.htaccess)
RUN docker-php-ext-install pdo_mysql \
 && a2enmod rewrite \
 && sed -i '/<Directory \/var\/www\/>/,/<\/Directory>/ s/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf

ENV TZ=Asia/Jakarta

# Batas upload foto bukti (aplikasi mengizinkan 5 MB, default PHP cuma 2 MB)
RUN printf "upload_max_filesize=6M\npost_max_size=8M\n" > /usr/local/etc/php/conf.d/uploads.ini

COPY . /var/www/html/
RUN chown -R www-data:www-data /var/www/html/uploads
