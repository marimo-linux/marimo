#!/usr/bin/env bash
# 公開中の[marimo]リポジトリをGitHub Releasesから repo/x86_64/ に取得する
#   CIなど、手元に repo/ がない環境で build-repo.sh / build.sh を使うための準備
set -euo pipefail
cd "$(dirname "$0")"

GH_REPO="${MARIMO_GH_REPO:-marimo-linux/marimo}"
DEST="repo/x86_64"

rm -rf "$DEST" && mkdir -p "$DEST"
gh release download repo-x86_64 -R "$GH_REPO" -D "$DEST"

# Releasesでは実ファイルにしているので、repo-addが扱う名前とシンボリックリンクに戻す
cd "$DEST"
for db in db files; do
  mv "marimo.$db" "marimo.$db.tar.gz"
  mv "marimo.$db.sig" "marimo.$db.tar.gz.sig"
  ln -s "marimo.$db.tar.gz" "marimo.$db"
  ln -s "marimo.$db.tar.gz.sig" "marimo.$db.sig"
done
ls -1 *.pkg.tar.zst
