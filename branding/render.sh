#!/usr/bin/env bash
# branding/splash.svg から起動メニュー背景 (profile/syslinux/splash.png) を生成する
# ロゴの PNG は pkgs/marimo-release の build() で生成される
set -euo pipefail
cd "$(dirname "$0")/.."
docker run --rm -v "$PWD":/w -w /w archlinux:latest bash -euc "
  pacman -Sy --noconfirm --needed librsvg noto-fonts >/dev/null
  rsvg-convert -w 640 -h 480 branding/splash.svg -o profile/syslinux/splash.png
  chown $(id -u):$(id -g) profile/syslinux/splash.png
"
