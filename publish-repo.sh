#!/usr/bin/env bash
# [marimo] リポジトリを GitHub Releases に公開する
#   repo/x86_64/ の内容をリリース "repo-x86_64" のアセットとしてアップロードする。
#   pacman からは次の URL で参照される:
#     Server = https://github.com/<owner>/<repo>/releases/download/repo-$arch
#   使い方: ./publish-repo.sh           （先に ./build-repo.sh で署名済みビルドを作っておく）
#   公開先: $MARIMO_GH_REPO（既定 marimo-linux/marimo）
set -euo pipefail
cd "$(dirname "$0")"

GH_REPO="${MARIMO_GH_REPO:-marimo-linux/marimo}"
ARCH=x86_64
TAG="repo-$ARCH"
SRC="repo/$ARCH"

[ -f "$SRC/marimo.db.tar.gz.sig" ] || { echo "$SRC に署名済み DB がありません。./build-repo.sh を実行してください" >&2; exit 1; }

# Releases ではシンボリックリンクが使えないので、実ファイルとしてステージングする
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp "$SRC"/*.pkg.tar.zst "$SRC"/*.pkg.tar.zst.sig "$STAGE"/
for db in db files; do
  cp "$SRC/marimo.$db.tar.gz"     "$STAGE/marimo.$db"
  cp "$SRC/marimo.$db.tar.gz.sig" "$STAGE/marimo.$db.sig"
done

# 署名をすべて確認してからアップロードする
SIGN_KEY="$(cut -d: -f1 pkgs/marimo-keyring/marimo-trusted)"
KEYRING="$(mktemp -d)"
trap 'rm -rf "$STAGE" "$KEYRING"' EXIT
GNUPGHOME="$KEYRING" gpg --quiet --import pkgs/marimo-keyring/marimo.gpg 2>/dev/null
for sig in "$STAGE"/*.sig; do
  GNUPGHOME="$KEYRING" gpg --quiet --status-fd 1 --verify "$sig" "${sig%.sig}" 2>/dev/null \
    | grep -q "VALIDSIG $SIGN_KEY" || { echo "署名が不正です: $(basename "$sig")" >&2; exit 1; }
done

if ! gh release view "$TAG" -R "$GH_REPO" >/dev/null 2>&1; then
  gh release create "$TAG" -R "$GH_REPO" --latest=false \
    --title "[marimo] $ARCH パッケージリポジトリ" \
    --notes "Marimo Linux の pacman リポジトリです。pacman.conf の Server に https://github.com/$GH_REPO/releases/download/repo-\$arch を指定して使います。"
fi

# パッケージを先に、DB を最後にアップロード（DB が未アップロードのパッケージを指さないように）
gh release upload "$TAG" -R "$GH_REPO" --clobber "$STAGE"/*.pkg.tar.zst "$STAGE"/*.pkg.tar.zst.sig
gh release upload "$TAG" -R "$GH_REPO" --clobber "$STAGE"/marimo.{db,files}{,.sig}

# 古いバージョンなど、手元にないアセットを削除
gh release view "$TAG" -R "$GH_REPO" --json assets -q '.assets[].name' | while read -r name; do
  [ -e "$STAGE/$name" ] || { echo "削除: $name"; gh release delete-asset "$TAG" "$name" -R "$GH_REPO" -y; }
done

echo "公開しました: https://github.com/$GH_REPO/releases/tag/$TAG"
