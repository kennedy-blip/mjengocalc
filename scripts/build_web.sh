#!/usr/bin/env bash
set -euo pipefail
if ! command -v flutter >/dev/null 2>&1; then
 git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$HOME/flutter"
 export PATH="$HOME/flutter/bin:$PATH"
fi
flutter config --enable-web
flutter pub get
flutter build web --wasm --release
mkdir -p build/web/downloads
if curl --fail --location --silent --show-error https://github.com/kennedy-blip/mjengocalc/releases/latest/download/app-release.apk --output build/web/downloads/mjengocalc.apk; then
  echo 'Bundled latest Android APK.'
else
  echo 'No published APK release yet; the in-app download link will be available after the first successful Android workflow.'
  rm -f build/web/downloads/mjengocalc.apk
fi
