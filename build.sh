#!/usr/bin/env bash
# Marimo Linux ISO ビルドスクリプト
# Docker 上の Arch Linux コンテナで mkarchiso を実行する（ホストに archiso 不要）
set -euo pipefail
cd "$(dirname "$0")"

OUT_DIR="${OUT_DIR:-$PWD/out}"
WORK_DIR="${WORK_DIR:-/tmp/marimo-work}"   # コンテナ内（tmpfs ではない）
[ -f repo/x86_64/marimo.db.tar.gz ] || { echo "repo/ がありません。先に ./build-repo.sh を実行してください" >&2; exit 1; }
mkdir -p "$OUT_DIR"

docker run --rm --privileged \
  -v "$PWD/profile":/profile:ro \
  -v "$OUT_DIR":/out \
  -v "$PWD/repo":/repo:ro \
  -v marimo-pacman-cache:/var/cache/pacman/pkg \
  archlinux:latest bash -euc "
    pacman -Syu --noconfirm --needed archiso
    mkarchiso -v -w '$WORK_DIR' -o /out /profile
    chown -R $(id -u):$(id -g) /out
  "

echo
echo "完成: $(ls -1t "$OUT_DIR"/*.iso | head -1)"
