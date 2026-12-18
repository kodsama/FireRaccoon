#!/bin/bash
# Renders the Play images for every listing language. Japanese and Chinese need
# /Library/Fonts/Arial Unicode.ttf, which macOS ships.
set -euo pipefail
cd "$(dirname "$0")/../.."
for dir in fastlane/metadata/android/*/; do
  locale=$(basename "$dir")
  echo "== $locale"
  flutter test tool/store_listing/store_screenshots_test.dart \
    --dart-define=STORE_LOCALE="$locale"
done
