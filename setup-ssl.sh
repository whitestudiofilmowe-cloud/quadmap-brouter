#!/bin/bash
# Instaluje Certbot i pobiera certyfikat Let's Encrypt
# Uruchom po tym jak domena wskazuje na serwer (DNS propagacja)
# Użycie: bash setup-ssl.sh brouter.quadmap.pl

set -e

DOMAIN=${1:-"brouter.quadmap.pl"}

echo "Konfiguracja SSL dla: $DOMAIN"

# Zainstaluj certbot (Ubuntu/Debian)
apt-get update -qq
apt-get install -y certbot

# Zatrzymaj nginx jeśli działa (port 80 musi być wolny)
docker compose stop nginx 2>/dev/null || true

# Pobierz certyfikat (standalone mode — nginx wyłączony)
certbot certonly \
  --standalone \
  --non-interactive \
  --agree-tos \
  --email admin@quadmap.pl \
  -d "$DOMAIN"

# Skopiuj certyfikaty do katalogu nginx
mkdir -p ./nginx/ssl
cp /etc/letsencrypt/live/$DOMAIN/fullchain.pem ./nginx/ssl/
cp /etc/letsencrypt/live/$DOMAIN/privkey.pem   ./nginx/ssl/
chmod 600 ./nginx/ssl/privkey.pem

echo "Certyfikat zainstalowany w ./nginx/ssl/"
echo "Uruchom: docker compose up -d"

# Cron do auto-odnowienia (co 12h sprawdza czy trzeba odnowić)
(crontab -l 2>/dev/null; echo "0 */12 * * * certbot renew --quiet && cp /etc/letsencrypt/live/$DOMAIN/fullchain.pem /root/brouter-server/nginx/ssl/ && cp /etc/letsencrypt/live/$DOMAIN/privkey.pem /root/brouter-server/nginx/ssl/ && docker compose -f /root/brouter-server/docker-compose.yml restart nginx") | crontab -
echo "Auto-odnowienie certyfikatu: skonfigurowane (cron)"
