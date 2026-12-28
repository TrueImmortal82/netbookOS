#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Error: build-iso.sh must run as root (e.g. wsl -d Ubuntu -u root)." >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Load config (strip CR just in case edited on Windows)
# shellcheck disable=SC1090
source <(tr -d '\r' < "$PROJECT_DIR/config.env")

BUILD_ROOT="/var/tmp/netbookos-build"
CHROOT_DIR="$BUILD_ROOT/chroot"
ISO_DIR="$BUILD_ROOT/iso"
OUT_DIR="$PROJECT_DIR/out"

for tool in debootstrap mksquashfs xorriso; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Missing required tool: $tool" >&2
    echo "Run: sudo bash $SCRIPT_DIR/setup-wsl-deps.sh" >&2
    exit 1
  fi
done

if [ ! -f /usr/lib/ISOLINUX/isolinux.bin ] || [ ! -f /usr/lib/ISOLINUX/isohdpfx.bin ]; then
  echo "Missing ISOLINUX files. Run: sudo bash $SCRIPT_DIR/setup-wsl-deps.sh" >&2
  exit 1
fi

cleanup() {
  set +e
  for mnt in "$CHROOT_DIR/dev/pts" "$CHROOT_DIR/dev" "$CHROOT_DIR/proc" "$CHROOT_DIR/sys"; do
    if mountpoint -q "$mnt" 2>/dev/null; then
      umount -lf "$mnt"
    fi
  done
}
trap cleanup EXIT

echo "=================================================="
echo " Building ${OS_NAME} ${OS_VERSION} (${DEBIAN_ARCH})"
echo " Build directory: ${BUILD_ROOT}"
echo " Output ISO     : ${OUT_DIR}/${ISO_FILENAME}"
echo "=================================================="

rm -rf "$BUILD_ROOT"
mkdir -p "$CHROOT_DIR" "$ISO_DIR/live" "$ISO_DIR/isolinux" "$OUT_DIR"

echo "[1/5] Bootstrapping minimal Debian ${DEBIAN_SUITE} (${DEBIAN_ARCH})..."
debootstrap \
  --arch="$DEBIAN_ARCH" \
  --variant=minbase \
  --components=main,contrib,non-free,non-free-firmware \
  "$DEBIAN_SUITE" \
  "$CHROOT_DIR" \
  "$DEBIAN_MIRROR"

echo "[2/5] Preparing chroot environment..."
mkdir -p "$CHROOT_DIR/tmp/netbookos-build"
cp -a "$PROJECT_DIR/config.env" "$CHROOT_DIR/tmp/netbookos-build/"
cp -a "$PROJECT_DIR/packages" "$CHROOT_DIR/tmp/netbookos-build/"
cp -a "$PROJECT_DIR/overlay" "$CHROOT_DIR/tmp/netbookos-build/"
cp -a "$PROJECT_DIR/scripts/chroot-setup.sh" "$CHROOT_DIR/tmp/netbookos-build/"

# Normalize CRLF -> LF on copied text/config/scripts inside chroot temp
find "$CHROOT_DIR/tmp/netbookos-build" -type f -exec sed -i 's/\r$//' {} +
chmod +x "$CHROOT_DIR/tmp/netbookos-build/chroot-setup.sh"

mount --bind /dev "$CHROOT_DIR/dev"
mount --bind /dev/pts "$CHROOT_DIR/dev/pts"
mount -t proc proc "$CHROOT_DIR/proc"
mount -t sysfs sys "$CHROOT_DIR/sys"

# Ensure DNS works inside chroot
cp -L /etc/resolv.conf "$CHROOT_DIR/etc/resolv.conf" || true

echo "[3/5] Running chroot setup (kernel, XFCE Mint desk, apps, tweaks)..."
chroot "$CHROOT_DIR" /bin/bash /tmp/netbookos-build/chroot-setup.sh

cleanup

echo "[4/5] Packing squashfs root filesystem (${SQUASHFS_COMP})..."
VMLINUZ="$(find "$CHROOT_DIR/boot" -maxdepth 1 -name 'vmlinuz-*' | sort | tail -n 1)"
INITRD="$(find "$CHROOT_DIR/boot" -maxdepth 1 -name 'initrd.img-*' | sort | tail -n 1)"

if [ -z "$VMLINUZ" ] || [ -z "$INITRD" ]; then
  echo "Error: kernel or initrd not found in $CHROOT_DIR/boot" >&2
  exit 1
fi

cp "$VMLINUZ" "$ISO_DIR/live/vmlinuz"
cp "$INITRD" "$ISO_DIR/live/initrd"

mksquashfs "$CHROOT_DIR" "$ISO_DIR/live/filesystem.squashfs" \
  -comp "$SQUASHFS_COMP"

echo "[5/5] Creating bootable Legacy-BIOS Hybrid ISO (graphical vesamenu)..."
cp /usr/lib/ISOLINUX/isolinux.bin "$ISO_DIR/isolinux/"
cp /usr/lib/syslinux/modules/bios/ldlinux.c32 "$ISO_DIR/isolinux/"
cp /usr/lib/syslinux/modules/bios/vesamenu.c32 "$ISO_DIR/isolinux/"
cp /usr/lib/syslinux/modules/bios/libcom32.c32 "$ISO_DIR/isolinux/"
cp /usr/lib/syslinux/modules/bios/libutil.c32 "$ISO_DIR/isolinux/"
cp "$CHROOT_DIR/boot/grub/netbookos-boot.png" "$ISO_DIR/isolinux/splash.png"

cat > "$ISO_DIR/isolinux/isolinux.cfg" <<EOF
UI vesamenu.c32
PROMPT 0
TIMEOUT 60
DEFAULT netbookos

MENU BACKGROUND splash.png
MENU RESOLUTION 640 480
MENU TITLE       NetbookOS ${OS_VERSION} (Eee PC)
MENU VSHIFT      8
MENU HSHIFT      17
MENU WIDTH       46
MENU MARGIN      3
MENU ROWS        6
MENU TABMSGROW   13
MENU TIMEOUTROW  14
MENU CMDLINEROW  16

MENU COLOR screen       37;40      #00000000 #00000000 none
MENU COLOR border       30;44      #00000000 #00000000 none
MENU COLOR title        1;36;40    #ff6ee7b7 #00000000 std
MENU COLOR unsel        37;40      #ffe2e8f0 #00000000 std
MENU COLOR sel          30;42      #ff0b1f16 #ff35b97d none
MENU COLOR hotkey       1;32;40    #ff35b97d #00000000 std
MENU COLOR hotsel       1;30;42    #ff0b1f16 #ff35b97d none
MENU COLOR timeout_msg  37;40      #ff94a3b8 #00000000 std
MENU COLOR timeout      1;32;40    #ff35b97d #00000000 std
MENU COLOR tabmsg       37;40      #ff64748b #00000000 std

LABEL netbookos
  MENU LABEL ^1. Start ${OS_NAME} (Live Work Desk)
  KERNEL /live/vmlinuz
  APPEND initrd=/live/initrd boot=live components noprompt quiet splash mitigations=off loglevel=3 vt.global_cursor_default=0

LABEL netbookos-safe
  MENU LABEL ^2. Start ${OS_NAME} (Safe Graphics)
  KERNEL /live/vmlinuz
  APPEND initrd=/live/initrd boot=live components noprompt nomodeset mitigations=off

LABEL netbookos-toram
  MENU LABEL ^3. Start ${OS_NAME} (Load into RAM)
  KERNEL /live/vmlinuz
  APPEND initrd=/live/initrd boot=live components noprompt toram quiet splash mitigations=off loglevel=3 vt.global_cursor_default=0

LABEL netbookos-recovery
  MENU LABEL ^4. ${OS_NAME} Recovery (Keep Data)
  KERNEL /live/vmlinuz
  APPEND initrd=/live/initrd boot=live components noprompt netbookos-recovery quiet splash mitigations=off loglevel=3 vt.global_cursor_default=0
EOF

xorriso -as mkisofs \
  -iso-level 3 \
  -full-iso9660-filenames \
  -volid "$ISO_VOLUME_ID" \
  -isohybrid-mbr /usr/lib/ISOLINUX/isohdpfx.bin \
  -eltorito-boot isolinux/isolinux.bin \
  -eltorito-catalog isolinux/boot.cat \
  -no-emul-boot \
  -boot-load-size 4 \
  -boot-info-table \
  -output "$OUT_DIR/$ISO_FILENAME" \
  "$ISO_DIR"

echo "=================================================="
echo " SUCCESS! ISO ready:"
echo "   $OUT_DIR/$ISO_FILENAME"
ls -lh "$OUT_DIR/$ISO_FILENAME"
echo "=================================================="
