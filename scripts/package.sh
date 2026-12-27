#!/usr/bin/env bash
# Builds the macOS release and puts the installer with its checksum into dist/.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
[[ "$(uname)" == Darwin ]] || { echo "make package 只支持 macOS，Windows 安装包见 README" >&2; exit 1; }

BUNDLE="$ROOT/.build/cargo/release/bundle"
APP="$BUNDLE/macos/VaultMerge.app"
trap 'bash "$ROOT/scripts/unregister-built-apps.sh"' EXIT

# An image left from another version would make the source of the copy below ambiguous.
rm -rf "$BUNDLE"
npm run tauri -- build -- --locked

codesign --verify --deep --strict "$APP"
VERSION="$(plutil -extract CFBundleShortVersionString raw "$APP/Contents/Info.plist")"
ARCH="$(lipo -archs "$APP/Contents/MacOS/vaultmerge")"
PACKAGE="VaultMerge-$VERSION-macOS-$ARCH.dmg"

mkdir -p dist
cp "$BUNDLE"/dmg/*.dmg "dist/$PACKAGE"
(cd dist && shasum -a 256 "$PACKAGE" > SHA256SUMS)
echo "已打包：dist/$PACKAGE"
