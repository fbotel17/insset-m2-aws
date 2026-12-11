#!/bin/bash
set -e

# 1. Installer Nginx
apt-get update
apt-get install -y nginx

# 2. Le faire écouter sur le port 8080 au lieu de 80
sed -i 's/listen 80 default_server;/listen 8080 default_server;/; s/listen \[::\]:80 default_server;/listen [::]:8080 default_server;/' /etc/nginx/sites-enabled/default

# 3. Déployer le site (version v1.0.0)
curl -fsSL https://github.com/Lowess/restaurant-landingpage/archive/v1.0.0.tar.gz -o /tmp/web.tar.gz
tar xzf /tmp/web.tar.gz --strip 1 -C /var/www/html
rm -f /tmp/web.tar.gz

# 4. Redémarrer Nginx
systemctl restart nginx
