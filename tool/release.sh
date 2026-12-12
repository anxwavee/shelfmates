#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=$(grep '^version:' pubspec.yaml | sed 's/version: *//; s/+.*//')
FLAVOUR=${1:-prod}
EXTRA=()
SUFFIX=""
if [ "$FLAVOUR" = "fakes" ]; then
  EXTRA=(--dart-define=USE_FAKES=true)
  SUFFIX="-fakes"
fi

if [ ! -f android/key.properties ]; then
  echo "android/key.properties is missing: the APK would be debug-signed." >&2
  exit 1
fi

SYMBOLS="build/symbols/v$VERSION$SUFFIX"
flutter build apk --release \
  --target-platform android-arm64 \
  --obfuscate --split-debug-info="$SYMBOLS" \
  --dart-define-from-file=env/prod.json \
  "${EXTRA[@]+"${EXTRA[@]}"}"

mkdir -p dist
cp build/app/outputs/flutter-apk/app-release.apk \
  "dist/shelfmates-v$VERSION$SUFFIX-arm64.apk"
(cd build/symbols && zip -qr "../../dist/symbols-v$VERSION$SUFFIX.zip" "v$VERSION$SUFFIX")

echo "Done:"
ls -lh dist/*"v$VERSION$SUFFIX"*
