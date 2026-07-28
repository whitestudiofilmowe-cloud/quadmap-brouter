#!/bin/sh
# Pobiera brakujące kafelki RD5 przy pierwszym starcie (persistent volume pusty)
# Potem uruchamia BRouter

set -e

BASE_URL="https://brouter.de/brouter/segments4"
SEG_DIR="/brouter/segments4"

mkdir -p "$SEG_DIR"

# Polska + sąsiedzi — pobierz tylko brakujące
TILES="E10_N45 E10_N50 E10_N55 E15_N45 E15_N50 E15_N55 E20_N45 E20_N50 E20_N55 E25_N45 E25_N50 E25_N55"

for tile in $TILES; do
  f="$SEG_DIR/${tile}.rd5"
  if [ -f "$f" ]; then
    echo "[entrypoint] $tile — już istnieje"
  else
    echo "[entrypoint] Pobieram $tile ..."
    curl -sL --fail "$BASE_URL/${tile}.rd5" -o "$f" \
      && echo "[entrypoint] $tile OK ($(du -sh $f | cut -f1))" \
      || { echo "[entrypoint] BŁĄD pobierania $tile"; rm -f "$f"; }
  fi
done

echo "[entrypoint] Startuję BRouter..."
exec java -Xmx512m -Xms256m \
  -DmaxRunningTime="${BROUTER_MAXRUNNINGTIME:-180}" \
  -cp "/brouter/brouter-${BROUTER_VERSION}-all.jar" \
  btools.server.RouteServer \
  /brouter/segments4 /brouter/profiles2 /brouter/customprofiles \
  "${BROUTER_PORT:-17777}" "${BROUTER_MAXTHREADS:-4}"
