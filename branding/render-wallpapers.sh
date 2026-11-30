#!/usr/bin/env bash
# branding/wallpapers/*.svg から壁紙 (pkgs/marimo-release/wallpaper-<名前>-{1920x1080,3840x2160}.jpg) を生成する
set -euo pipefail
cd "$(dirname "$0")/.."
docker run --rm -v "$PWD":/w -w /w archlinux:latest bash -euc "
  pacman -Sy --noconfirm --needed librsvg noto-fonts imagemagick >/dev/null
  for pair in A-aurora:Marimo C-geometric:Marimo-Geometric; do
    src=\${pair%%:*}; name=\${pair##*:}
    for size in 1920x1080 3840x2160; do
      rsvg-convert -w \${size%x*} -h \${size#*x} branding/wallpapers/\$src.svg -o /tmp/w.png
      magick /tmp/w.png -quality 90 pkgs/marimo-release/wallpaper-\$name-\$size.jpg
    done
  done
  chown $(id -u):$(id -g) pkgs/marimo-release/wallpaper-*.jpg
"
