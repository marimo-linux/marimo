#!/bin/bash
# NVIDIAドライバーの後始末(ライブ環境側で実行し、インストール先は --root で指定する)
#   Turing以降のGPUがなければ、ライブ環境用に入っているドライバーをインストール先から外す
set -uo pipefail
ROOT="${1:?usage: nvidia.sh <root>}"

if /usr/local/lib/marimo-installer/gpu-select.sh check; then
  echo "NVIDIA GPU(Turing以降)を検出。ドライバーを残します"
  exit 0
fi

echo "==> NVIDIA GPU(Turing以降)なし。ドライバーを削除"
rm -f "$ROOT/etc/modprobe.d/marimo-nvidia.conf"
pacman -Rns --noconfirm --root "$ROOT" --dbpath "$ROOT/var/lib/pacman" --config "$ROOT/etc/pacman.conf" \
  nvidia-open nvidia-utils libva-nvidia-driver || echo "削除に失敗しました。続行します"
exit 0
