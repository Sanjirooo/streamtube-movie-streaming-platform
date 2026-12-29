#!/bin/sh
set -e
# Railway kadang nyalain 2 MPM Apache sekaligus; paksa cuma prefork.
rm -f /etc/apache2/mods-enabled/mpm_event.* /etc/apache2/mods-enabled/mpm_worker.*
sed -ri "s/^Listen .*/Listen ${PORT:-80}/" /etc/apache2/ports.conf
sed -ri "s/<VirtualHost \*:[0-9]+>/<VirtualHost *:${PORT:-80}>/" /etc/apache2/sites-available/000-default.conf
mkdir -p assets/uploads/avatars
chown -R www-data:www-data assets/uploads
php docker/init-db.php
exec apache2-foreground
