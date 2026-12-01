#!/bin/bash
# デスクトップ環境の入れ替え(ライブ環境側で実行し、インストール先は--rootで指定する)
#   インストール先はライブ環境のコピーなのでKDE Plasmaが入っている。
#   ほかのデスクトップが選ばれたら、それを入れてからPlasmaを外す。
set -uo pipefail
ROOT="${1:?usage: desktop.sh <root> [plasma|gnome|hyprland]}"
DESKTOP="${2:-plasma}"

case "$DESKTOP" in
  plasma) echo "KDE Plasmaのままにします"; exit 0 ;;
  gnome|hyprland) ;;
  *) echo "不明なデスクトップ: $DESKTOP。KDE Plasmaのままにします"; exit 0 ;;
esac

cache="$ROOT/var/cache/pacman/pkg"
pac=(pacman --noconfirm --root "$ROOT" --dbpath "$ROOT/var/lib/pacman"
     --config "$ROOT/etc/pacman.conf" --cachedir "$cache")

echo "==> marimo-desktop-${DESKTOP}をインストール"
if ! { timeout 200 "${pac[@]}" -Sy && "${pac[@]}" -S --needed "marimo-desktop-$DESKTOP"; }; then
  echo "インストールできませんでした(インターネット接続を確認してください)。KDE Plasmaのままにします" >&2
  rm -f "$cache"/*
  exit 1
fi

echo "==> KDE Plasmaを削除"
"${pac[@]}" -Rns marimo-desktop-plasma || echo "削除に失敗しました。続行します"
rm -f "$cache"/*
exit 0
