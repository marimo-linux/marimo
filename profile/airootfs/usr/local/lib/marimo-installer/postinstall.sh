#!/bin/bash
# Marimo Linux: インストール先の後処理（Calamares の shellprocess から chroot 内で実行）
#   - ライブ環境専用の設定を取り除く
#   - archiso が空にした /boot にカーネルを戻し、標準の mkinitcpio preset を置く
#   - pacman の鍵束を初期化する
set -euo pipefail

echo "==> ライブ環境専用の設定を削除"
rm -f /etc/sddm.conf.d/autologin.conf \
      /etc/sudoers.d/10-marimo-live \
      /etc/polkit-1/rules.d/49-marimo-live.rules \
      /etc/tmpfiles.d/marimo-live.conf \
      /etc/udev/rules.d/90-marimo-live-hide-internal.rules \
      /etc/systemd/system/marimo-live-gpu.service \
      /etc/systemd/system/multi-user.target.wants/marimo-live-gpu.service \
      /etc/mkinitcpio.conf.d/archiso.conf \
      /etc/systemd/system/etc-pacman.d-gnupg.mount \
      /etc/systemd/journald.conf.d/volatile-storage.conf \
      /etc/systemd/logind.conf.d/do-not-suspend.conf \
      /etc/systemd/resolved.conf.d/archiso.conf \
      /etc/ssh/sshd_config.d/10-archiso.conf \
      /etc/systemd/system/multi-user.target.wants/sshd.service \
      /root/.automated_script.sh /root/.zlogin /etc/motd \
      /usr/local/bin/choose-mirror /usr/local/bin/Installation_guide /usr/local/bin/livecd-sound
rm -rf /etc/systemd/system/getty@tty1.service.d \
       /usr/local/share/livecd-sound \
       /etc/calamares
for unit in choose-mirror pacman-init livecd-talk livecd-alsa-unmuter; do
    rm -f "/etc/systemd/system/$unit.service" \
          /etc/systemd/system/*.target.wants/"$unit.service"
done

echo "==> root アカウントをロック（管理は sudo で行う）"
passwd -l root

echo "==> カーネルを /boot に配置"
for d in /usr/lib/modules/*/; do
    if [ -f "$d/pkgbase" ] && [ -f "$d/vmlinuz" ]; then
        install -Dm644 "$d/vmlinuz" "/boot/vmlinuz-$(cat "$d/pkgbase")"
    fi
done
test -f /boot/vmlinuz-linux
cat > /etc/mkinitcpio.d/linux.preset <<'PRESET'
# mkinitcpio preset file for the 'linux' package
ALL_kver="/boot/vmlinuz-linux"
PRESETS=('default')
default_image="/boot/initramfs-linux.img"
PRESET

echo "==> pacman の鍵束を初期化"
pacman-key --init
pacman-key --populate archlinux marimo

echo "==> [marimo] リポジトリを登録"
if ! grep -q '^\[marimo\]' /etc/pacman.conf; then
  cat >> /etc/pacman.conf <<'REPO'

# Marimo Linux 独自パッケージ（marimo-release, marimo-keyring など）
[marimo]
SigLevel = Required
Server = https://github.com/marimo-linux/marimo/releases/download/repo-$arch
REPO
fi

# このスクリプト自身も不要なので削除
rm -rf /usr/local/lib/marimo-installer
echo "==> 完了"
