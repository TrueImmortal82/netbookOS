#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run as root (e.g. sudo $0 or wsl -u root)" >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  debootstrap \
  debian-archive-keyring \
  squashfs-tools \
  xorriso \
  isolinux \
  syslinux-common \
  dosfstools \
  mtools \
  qemu-system-x86 \
  ca-certificates

echo "[NetbookOS] WSL2 build dependencies installed successfully."
