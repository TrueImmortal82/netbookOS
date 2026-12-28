#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck disable=SC1090
source <(tr -d '\r' < "$PROJECT_DIR/config.env")

ISO_PATH="${1:-$PROJECT_DIR/out/$ISO_FILENAME}"

if [ ! -f "$ISO_PATH" ]; then
  echo "ISO not found: $ISO_PATH" >&2
  echo "Build it first with: .\\build.ps1" >&2
  exit 1
fi

KVM_ARGS=()
if [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
  KVM_ARGS=(-enable-kvm)
fi

echo "[NetbookOS] Launching QEMU (i386, 2 GB RAM, 2 cores): $ISO_PATH"
exec qemu-system-i386 \
  "${KVM_ARGS[@]}" \
  -m 2048 \
  -smp 2 \
  -vga std \
  -net nic,model=e1000 \
  -net user \
  -boot d \
  -cdrom "$ISO_PATH"
