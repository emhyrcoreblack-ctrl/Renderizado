#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
V=0.160.0
OUT=android/app/src/main/assets/www

SRC=$(find . -maxdepth 2 -iname '*.html' -not -path './android/*' -not -path './.git/*' | head -n 1)
if [ -z "$SRC" ]; then
  echo "ERROR: no encontre ningun .html. Archivos en el repo:"; ls -la; exit 1
fi
echo "Usando HTML: $SRC"

rm -rf "$OUT" && mkdir -p "$OUT/vendor/three/examples"
TMP=$(mktemp -d)
( cd "$TMP" && npm pack "three@$V" --silent && tar xzf "three-$V.tgz" )
cp -r "$TMP/package/build" "$OUT/vendor/three/build"
cp -r "$TMP/package/examples/jsm" "$OUT/vendor/three/examples/jsm"
sed -e "s#https://cdn.jsdelivr.net/npm/three@$V/build/three.module.js#./vendor/three/build/three.module.js#" \
    -e "s#https://cdn.jsdelivr.net/npm/three@$V/examples/jsm/#./vendor/three/examples/jsm/#" \
    "$SRC" > "$OUT/index.html"
if grep -q "cdn.jsdelivr" "$OUT/index.html"; then echo "ERROR: quedo una referencia al CDN"; exit 1; fi
echo "Assets listos en $OUT"
