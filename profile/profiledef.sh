#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="marimo"
iso_label="MARIMO_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="Marimo Project"
iso_application="Marimo Linux Live"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="marimo"
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86,arm64' '-b' '1M' '-Xdict-size' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
kernel_params_aarch64="clk_ignore_unused pd_ignore_unused arm64.nopauth"
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/root/.automated_script.sh"]="0:0:755"
  ["/root/.gnupg"]="0:0:700"
  ["/usr/local/bin/choose-mirror"]="0:0:755"
  ["/usr/local/bin/Installation_guide"]="0:0:755"
  ["/usr/local/bin/livecd-sound"]="0:0:755"
  ["/usr/local/lib/marimo-installer/postinstall.sh"]="0:0:755"
  ["/usr/local/lib/marimo-installer/nvidia.sh"]="0:0:755"
  ["/usr/local/lib/marimo-installer/desktop.sh"]="0:0:755"
  ["/usr/local/lib/marimo-installer/gpu-select.sh"]="0:0:755"
  ["/etc/sudoers.d"]="0:0:750"
  ["/etc/sudoers.d/10-marimo-live"]="0:0:440"
  ["/etc/gshadow"]="0:0:400"
  ["/home/marimo"]="1000:1000:750"
  ["/home/marimo/デスクトップ/marimo-install.desktop"]="1000:1000:755"
)
