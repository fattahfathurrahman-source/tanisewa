FROM php:8.2-apache

RUN docker-php-ext-install pdo pdo_mysql mysqli \
    && a2enmod rewrite headers

COPY tanisewa_api/ /var/www/html/tanisewa_api/
COPY tanisewa_api/ /var/www/html/

RUN mkdir -p /var/www/html/tanisewa_api/uploads/master \
             /var/www/html/tanisewa_api/uploads/bukti_bayar \
             /var/www/html/tanisewa_api/uploads/kondisi \
    && chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html

# Support dynamic $PORT on Railway / Render
CMD ["sh", "-c", "sed -i \"s/Listen 80/Listen ${PORT:-80}/g\" /etc/apache2/ports.conf && sed -i \"s/:80/:${PORT:-80}/g\" /etc/apache2/sites-available/000-default.conf && apache2-foreground"]
