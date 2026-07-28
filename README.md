# QuadMap BRouter Server

## Struktura katalogów

```
brouter-server/
├── docker-compose.yml          # definicja usług
├── Dockerfile                  # obraz BRouter (Java 21)
├── download-rd5.sh             # pobieranie danych mapy
├── setup-ssl.sh                # konfiguracja HTTPS (Let's Encrypt)
├── custom-profiles/
│   ├── atv-adventure.brf       # profil TERENOWA (max teren)
│   └── atv-fast.brf            # profil SZYBKA TERENOWA (balans)
├── nginx/
│   ├── nginx.conf              # reverse proxy + cache + rate limit
│   └── ssl/                    # certyfikaty TLS (generowane przez setup-ssl.sh)
└── rd5data/                    # kafelki mapy OSM (pobrane przez download-rd5.sh)
```

## Pierwsze uruchomienie (na serwerze)

### 1. Zainstaluj Docker
```bash
curl -fsSL https://get.docker.com | sh
```

### 2. Skopiuj pliki na serwer
```bash
scp -r brouter-server/ root@IP_SERWERA:/root/brouter-server/
ssh root@IP_SERWERA
cd /root/brouter-server
```

### 3. Pobierz dane mapy (~3-4 GB, Polska + sąsiedzi)
```bash
bash download-rd5.sh
```

### 4. Skonfiguruj domenę i SSL
```bash
# Najpierw ustaw DNS: brouter.quadmap.pl → IP serwera
bash setup-ssl.sh brouter.quadmap.pl
```

### 5. Uruchom
```bash
docker compose up -d
```

### 6. Sprawdź czy działa
```bash
curl https://brouter.quadmap.pl/health
```

## Aktualizacja profilu ATV

Edytuj plik `.brf` lokalnie, skopiuj na serwer i przeładuj BRouter:
```bash
scp custom-profiles/atv-adventure.brf root@IP:/root/brouter-server/custom-profiles/
ssh root@IP "docker compose restart brouter"
```

Bez downtime dla nginx i cache — tylko BRouter restartuje (~5s).

## Zmiana URL w aplikacji

W `js/routing.js` zmień stałą `BROUTER_URL`:
```javascript
var BROUTER_URL = 'https://brouter.quadmap.pl/brouter';
```

## Monitoring

```bash
docker compose logs -f brouter    # logi routingu
docker compose logs -f nginx      # logi requestów
docker stats                      # RAM/CPU na żywo
```
