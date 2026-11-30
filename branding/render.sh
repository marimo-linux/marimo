#!/usr/bin/env bash
# branding/*.svg から profile 用の PNG を生成する（Docker 上の rsvg-convert を使用）
set -euo pipefail
cd "$(dirname "$0")/.."
docker run --rm -v "$PWD":/w -w /w archlinux:latest bash -euc "
  pacman -Sy --noconfirm --needed librsvg noto-fonts >/dev/null
  rsvg-convert -w 640 -h 480 branding/splash.svg      -o profile/syslinux/splash.png
  for s in 16 22 24 32 48 64 128 256; do
    d=profile/airootfs/usr/share/icons/hicolor/\${s}x\${s}/apps
    mkdir -p \$d
    rsvg-convert -w \$s -h \$s branding/marimo-logo.svg -o \$d/marimo-logo.png
  done
  mkdir -p profile/airootfs/usr/share/icons/hicolor/scalable/apps profile/airootfs/usr/share/pixmaps
  cp branding/marimo-logo.svg profile/airootfs/usr/share/icons/hicolor/scalable/apps/marimo-logo.svg
  cp branding/marimo-logo.svg profile/airootfs/usr/share/pixmaps/marimo-logo.svg
  rsvg-convert -w 256 -h 256 branding/marimo-logo.svg -o profile/airootfs/usr/share/pixmaps/marimo-logo.png
  chown -R $(id -u):$(id -g) profile
"
