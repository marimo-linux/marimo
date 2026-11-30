#!/bin/bash
# NVIDIA GPU(Turing以降)を検出したら、インストール先にオープンカーネルモジュール版ドライバーを入れる
#   ライブ環境側で実行し、インストール先は --root で指定する(chroot内は名前解決できないため)
#   失敗してもインストールは続ける(nouveauで動作する)
set -uo pipefail
ROOT="${1:?usage: nvidia.sh <root>}"

# PCIクラス03xx(ディスプレイ)のNVIDIA(10de)で、デバイスIDが0x1e00以上ならTuring以降
found=0
while read -r id; do
  [ $((16#$id)) -ge $((16#1e00)) ] && found=1
done < <(lspci -Dn -d 10de: | awk '$2 ~ /^03/ { split($3, a, ":"); print a[2] }')

if [ "$found" -eq 0 ]; then
  echo "NVIDIA GPU(Turing以降)は見つかりません。スキップします"
  exit 0
fi

echo "==> NVIDIA GPUを検出。ドライバーを導入します"
# dkmsはカーネルと同じ版のヘッダーが必要なので、カーネルも一緒に更新する
if ! pacman -Syu --noconfirm --needed \
    --config "$ROOT/etc/pacman.conf" --root "$ROOT" --dbpath "$ROOT/var/lib/pacman" \
    --cachedir "$ROOT/var/cache/pacman/pkg" \
    linux linux-headers nvidia-open-dkms nvidia-utils; then
  echo "ドライバーの導入に失敗しました。nouveauで続行します"
  exit 0
fi

install -Dm644 /dev/stdin "$ROOT/etc/modprobe.d/marimo-nvidia.conf" <<'CONF'
options nvidia_drm modeset=1 fbdev=1
CONF
