#!/bin/bash
# NVIDIA GPUの扱いを決める
#   check:  Turing以降(デバイスID 0x1e00以上)のNVIDIA GPUがあれば成功を返す
#   (引数なし) ライブ環境の起動時に、対応GPUならnvidia、それ以外のNVIDIA GPUならnouveauを読み込む
set -uo pipefail

has_turing() {
  local id
  while read -r id; do
    [ $((16#$id)) -ge $((16#1e00)) ] && return 0
  done < <(lspci -Dn -d 10de: | awk '$2 ~ /^03/ { split($3, a, ":"); print a[2] }')
  return 1
}

case "${1:-}" in
  check) has_turing ;;
  *)
    udevadm settle --timeout=20
    if has_turing; then
      modprobe nvidia_drm || modprobe nouveau
    elif [ -n "$(lspci -Dn -d 10de: | awk '$2 ~ /^03/')" ]; then
      modprobe nouveau
    fi
    ;;
esac
