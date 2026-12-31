#!/usr/bin/env bash
# Fails when a file that belongs to a release is not under the folder given,
# naming each one. The release workflow publishes only when this passes.
set -euo pipefail

missing=0
while read -r pattern; do
  if [ -z "$(find "$1" -type f -name "$pattern" -size +1M)" ]; then
    echo "::error::not built: $pattern"
    missing=1
  fi
done <<'FILES'
FireRaccoon-android.apk
FireRaccoon-android.aab
*.ipa
FireRaccoon-macos.dmg
fireraccoon_mcp-macos
*-windows-setup.exe
FireRaccoon-windows-x64.msi
FireRaccoon-windows-x64.zip
fireraccoon_mcp-windows-x64.exe
*.AppImage
*.deb
*.rpm
FireRaccoon-linux-x64.tar.gz
fireraccoon_mcp-linux-x64
FireRaccoon-web.tar.gz
FILES
if [ ! -f "$1/docker-artifacts/FireRaccoon-docker.txt" ]; then
  echo "::error::not pushed: the container image"
  missing=1
fi
exit "$missing"
