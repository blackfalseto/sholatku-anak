#!/usr/bin/env bash
# Menyiapkan folder platform (android/ios) sekali di runner CI.
# Folder platform tidak di-commit; dibuat ulang oleh `flutter create`
# supaya repo tetap ringkas dan selalu memakai template Flutter terbaru.
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -d android ] || [ ! -d ios ]; then
  echo "Membuat folder platform android + ios..."
  flutter create \
    --platforms=android,ios \
    --org com.blackfalseto \
    --project-name sholatku \
    --description "Sholatku Anak - jadwal sholat dan puasa untuk anak" \
    .
fi

# Template `flutter create` menambahkan tes bawaan yang memakai MyApp.
rm -f test/widget_test.dart

python3 tool/patch_platforms.py

echo "Platform siap."
