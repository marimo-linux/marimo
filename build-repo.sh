#!/usr/bin/env bash
# Marimo 独自リポジトリ [marimo] をビルドする
#   pkgs/<name>/PKGBUILD を Docker 上でビルドし、repo/x86_64/ にまとめて repo-add する。
#   使い方: ./build-repo.sh            # 全パッケージ
#           ./build-repo.sh marimo-release   # 指定したものだけ
#   署名鍵: $MARIMO_GNUPGHOME（既定 ~/.marimo-signing/gnupg）の鍵で全パッケージと DB に署名する。
#           秘密鍵はリポジトリに入れないこと。
set -euo pipefail
cd "$(dirname "$0")"

MARIMO_GNUPGHOME="${MARIMO_GNUPGHOME:-$HOME/.marimo-signing/gnupg}"
SIGN_KEY="$(cut -d: -f1 pkgs/marimo-keyring/marimo-trusted)"
if ! GNUPGHOME="$MARIMO_GNUPGHOME" gpg --list-secret-keys "$SIGN_KEY" >/dev/null 2>&1; then
  echo "署名鍵 $SIGN_KEY の秘密鍵が $MARIMO_GNUPGHOME にありません" >&2
  exit 1
fi

# ビルド順（依存されるものを先に）
ALL_PKGS=(ckbcomp calamares marimo-keyring marimo-release marimo-update-notifier marimo-desktop)
PKGS=("${@:-${ALL_PKGS[@]}}")

mkdir -p repo/x86_64
# ロゴの元データを marimo-release のソースとして渡す
cp branding/marimo-logo.svg pkgs/marimo-release/marimo-logo.svg

docker run --rm \
  -v "$PWD/pkgs":/pkgs:ro \
  -v "$PWD/repo":/repo \
  -v marimo-pacman-cache:/var/cache/pacman/pkg \
  -v "$MARIMO_GNUPGHOME":/gnupg:ro \
  -e SIGN_KEY="$SIGN_KEY" \
  -e PKGS="${PKGS[*]}" \
  -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
  archlinux:latest bash -euc '
    pacman -Syu --noconfirm --needed base-devel >/dev/null
    # ソース取得の一時的な失敗(HTTP/2の切断など)に備えて再試行する
    sed -i "s#https::/usr/bin/curl -qgb \"\" -fLC - --retry 3#https::/usr/bin/curl -qgb \"\" -fLC - --http1.1 --retry 5 --retry-all-errors#" /etc/makepkg.conf
    grep -q -- "--retry-all-errors" /etc/makepkg.conf
    useradd -m builder
    echo "builder ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/builder

    # ビルド済みの [marimo] を依存解決に使う(ローカルの一時利用なので署名検証なし)
    if [ -f /repo/x86_64/marimo.db.tar.gz ]; then
      printf "\n[marimo]\nSigLevel = Never\nServer = file:///repo/\$arch\n" >> /etc/pacman.conf
      pacman -Sy >/dev/null
    fi

    for p in $PKGS; do
      echo "==> building $p"
      rm -rf /build/$p && mkdir -p /build && cp -r /pkgs/$p /build/$p && chown -R builder /build
      sudo -u builder bash -c "cd /build/$p && makepkg --syncdeps --noconfirm --cleanbuild --force"
      for f in /build/$p/*.pkg.tar.zst; do
        case "$f" in *-debug-*) continue ;; esac
        rm -f /repo/x86_64/$(basename "$f" | sed -E "s/-[^-]+-[^-]+-[^-]+\.pkg\.tar\.zst$//")-[0-9]*.pkg.tar.zst{,.sig}
        cp "$f" /repo/x86_64/
        repo-add -q -R /repo/x86_64/marimo.db.tar.gz /repo/x86_64/$(basename "$f")
      done
      # 次のパッケージの依存解決用にリポジトリを登録・更新
      grep -q "^\[marimo\]" /etc/pacman.conf || \
        printf "\n[marimo]\nSigLevel = Never\nServer = file:///repo/\$arch\n" >> /etc/pacman.conf
      pacman -Sy >/dev/null
    done

    echo "==> 署名してリポジトリ DB を作り直す"
    mkdir -m 700 /tmp/gnupg && tar -C /gnupg --exclude="S.*" -cf - . | tar -C /tmp/gnupg -xf -  # gpg-agentのソケットは除く
    export GNUPGHOME=/tmp/gnupg
    cd /repo/x86_64
    rm -f *-debug-*.pkg.tar.zst* marimo.db* marimo.files*
    for f in *.pkg.tar.zst; do
      gpg --batch --yes --quiet --local-user "$SIGN_KEY" --detach-sign --no-armor "$f"
    done
    repo-add -q --sign --key "$SIGN_KEY" marimo.db.tar.gz *.pkg.tar.zst
    chown -R $HOST_UID:$HOST_GID /repo
  '
rm -f pkgs/marimo-release/marimo-logo.svg
echo
ls -1 repo/x86_64/*.pkg.tar.zst
