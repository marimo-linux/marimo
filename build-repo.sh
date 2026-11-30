#!/usr/bin/env bash
# Marimo 独自リポジトリ [marimo] をビルドする
#   pkgs/<name>/PKGBUILD を Docker 上でビルドし、repo/x86_64/ にまとめて repo-add する。
#   使い方: ./build-repo.sh            # 全パッケージ
#           ./build-repo.sh marimo-release   # 指定したものだけ
set -euo pipefail
cd "$(dirname "$0")"

# ビルド順（依存されるものを先に）
ALL_PKGS=(ckbcomp calamares marimo-release)
PKGS=("${@:-${ALL_PKGS[@]}}")

mkdir -p repo/x86_64
# ロゴの元データを marimo-release のソースとして渡す
cp branding/marimo-logo.svg pkgs/marimo-release/marimo-logo.svg

docker run --rm \
  -v "$PWD/pkgs":/pkgs:ro \
  -v "$PWD/repo":/repo \
  -v marimo-pacman-cache:/var/cache/pacman/pkg \
  -e PKGS="${PKGS[*]}" \
  -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
  archlinux:latest bash -euc '
    pacman -Syu --noconfirm --needed base-devel >/dev/null
    useradd -m builder
    echo "builder ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/builder

    # これまでにビルドした [marimo] パッケージを依存解決に使えるようにする
    if [ -f /repo/x86_64/marimo.db.tar.gz ]; then
      printf "\n[marimo]\nSigLevel = Optional TrustAll\nServer = file:///repo/\$arch\n" >> /etc/pacman.conf
    fi

    for p in $PKGS; do
      echo "==> building $p"
      rm -rf /build/$p && mkdir -p /build && cp -r /pkgs/$p /build/$p && chown -R builder /build
      sudo -u builder bash -c "cd /build/$p && makepkg --syncdeps --noconfirm --cleanbuild --force"
      for f in /build/$p/*.pkg.tar.zst; do
        rm -f /repo/x86_64/$(basename "$f" | sed -E "s/-[^-]+-[^-]+-[^-]+\.pkg\.tar\.zst$//")-[0-9]*.pkg.tar.zst
        cp "$f" /repo/x86_64/
        repo-add -q -R /repo/x86_64/marimo.db.tar.gz /repo/x86_64/$(basename "$f")
      done
      # 次のパッケージの依存解決用にリポジトリを登録・更新
      grep -q "^\[marimo\]" /etc/pacman.conf || \
        printf "\n[marimo]\nSigLevel = Optional TrustAll\nServer = file:///repo/\$arch\n" >> /etc/pacman.conf
      pacman -Sy >/dev/null
    done
    chown -R $HOST_UID:$HOST_GID /repo
  '
rm -f pkgs/marimo-release/marimo-logo.svg
echo
ls -1 repo/x86_64/*.pkg.tar.zst
