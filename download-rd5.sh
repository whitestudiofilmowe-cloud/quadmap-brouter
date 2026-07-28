#!/bin/bash
# Pobiera kafelki mapy .rd5 dla Polski i sąsiednich krajów
# Uruchom raz przed pierwszym startem BRouter: bash download-rd5.sh

set -e

BASE_URL="https://brouter.de/brouter/segments4"
OUT_DIR="./rd5data"

mkdir -p "$OUT_DIR"

TILES=(
  "E10_N45" "E10_N50" "E10_N55"
  "E15_N45" "E15_N50" "E15_N55"
  "E20_N45" "E20_N50" "E20_N55"
  "E25_N50" "E25_N55"
)

echo "Pobieram ${#TILES[@]} kafelków do $OUT_DIR"
echo ""

for tile in "${TILES[@]}"; do
  file="$OUT_DIR/${tile}.rd5"
  if [ -f "$file" ]; then
    echo "  ✓ $tile — już istnieje, pomijam"
    continue
  fi

  url="$BASE_URL/${tile}.rd5"
  echo -n "  ↓ $tile ... "
  if curl -sL --fail "$url" -o "$file"; then
    size=$(du -sh "$file" | cut -f1)
    echo "OK ($size)"
  else
    echo "BŁĄD"
    rm -f "$file"
  fi
done

echo ""
echo "Gotowe! Zawartość $OUT_DIR:"
ls -lh "$OUT_DIR/"
