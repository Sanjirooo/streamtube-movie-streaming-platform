FROM php:8.3-apache
RUN docker-php-ext-install pdo_mysql mysqli
WORKDIR /var/www/html
COPY . .
COPY docker/apache.conf /etc/apache2/conf-enabled/streamtube.conf
CMD ["sh", "docker/start.sh"]
