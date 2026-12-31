#!/usr/bin/env bash
# Builds dist/fireraccoon-<version>-linux.rpm from the finished Linux release
# build. Used by CI on every pull request and by the release workflow. Needs
# rpmbuild and patchelf.
#
# flutter_distributor's own .rpm target copies into a folder rpm no longer
# builds in since 4.20, so it never produced a file.
set -euo pipefail
cd "$(dirname "$0")/../.."

release="$PWD/build/linux/x64/release/bundle"
work="$PWD/build/rpm"
version="$(sed -n 's/^version:[[:space:]]*//p' pubspec.yaml | tr -d '[:space:]')"

mkdir -p "$work" dist
cp -a "$release" "$work/bundle"
# The plugins carry the path of the machine that built them as a place to load
# libraries from. Beside themselves is where they are.
for lib in "$work"/bundle/lib/*.so; do
  chmod 755 "$lib"
  if [ -n "$(patchelf --print-rpath "$lib")" ]; then
    # shellcheck disable=SC2016
    patchelf --set-rpath '$ORIGIN' "$lib"
  fi
done

rpmbuild -bb \
  --define "_topdir $work" \
  --define "_rpmdir $work/out" \
  --define "bundle $work/bundle" \
  --define "app_version ${version%%+*}" \
  --define "app_build ${version##*+}" \
  --define "desktop_file $PWD/packaging/linux/com.fireraccoon.desktop" \
  --define "icon_file $PWD/packaging/linux/icon_256.png" \
  packaging/linux/fireraccoon.spec
cp "$work"/out/x86_64/*.rpm "dist/fireraccoon-$version-linux.rpm"
