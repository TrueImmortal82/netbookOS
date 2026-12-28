#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
export LC_ALL=C
export LANG=C

WORK="/tmp/netbookos-build"
# shellcheck disable=SC1091
source "$WORK/config.env"

echo "[NetbookOS] Configuring APT repositories (${DEBIAN_SUITE} / ${DEBIAN_ARCH})..."
cat > /etc/apt/sources.list <<EOF
deb ${DEBIAN_MIRROR} ${DEBIAN_SUITE} main contrib non-free non-free-firmware
deb ${DEBIAN_MIRROR} ${DEBIAN_SUITE}-updates main contrib non-free non-free-firmware
deb http://security.debian.org/debian-security ${DEBIAN_SUITE}-security main contrib non-free non-free-firmware
EOF

apt-get update

read_pkg_list() {
  local file="$1"
  grep -Ev '^\s*(#|$)' "$file" | tr '\r\n' '  '
}

echo "[NetbookOS] Installing base packages & 686 kernel..."
# Pre-seed keyboard-configuration to avoid interactive prompts
echo "keyboard-configuration keyboard-configuration/layoutcode string us,ru" | debconf-set-selections
echo "keyboard-configuration keyboard-configuration/modelcode string pc105" | debconf-set-selections
echo "keyboard-configuration keyboard-configuration/toggle select Alt+Shift" | debconf-set-selections

# shellcheck disable=SC2046
apt-get install -y --no-install-recommends $(read_pkg_list "$WORK/packages/base.list")

echo "[NetbookOS] Installing Mint-style XFCE desktop..."
# shellcheck disable=SC2046
apt-get install -y --no-install-recommends $(read_pkg_list "$WORK/packages/desktop.list")

echo "[NetbookOS] Installing work & media applications..."
# shellcheck disable=SC2046
apt-get install -y --no-install-recommends $(read_pkg_list "$WORK/packages/apps.list")

echo "[NetbookOS] Configuring locales & timezone..."
sed -i 's/^# *\(en_US.UTF-8 UTF-8\)/\1/' /etc/locale.gen
sed -i 's/^# *\(ru_RU.UTF-8 UTF-8\)/\1/' /etc/locale.gen
locale-gen
update-locale LANG="${OS_LOCALE}"

ln -sf "/usr/share/zoneinfo/${OS_TIMEZONE}" /etc/localtime
echo "${OS_TIMEZONE}" > /etc/timezone

echo "[NetbookOS] Setting hostname and OS branding..."
echo "${OS_HOSTNAME}" > /etc/hostname
cat > /etc/hosts <<EOF
127.0.0.1	localhost
127.0.1.1	${OS_HOSTNAME}
::1		localhost ip6-localhost ip6-loopback
EOF

cat > /etc/os-release <<EOF
PRETTY_NAME="${OS_NAME} ${OS_VERSION} (Debian ${DEBIAN_SUITE} i386)"
NAME="${OS_NAME}"
VERSION_ID="${OS_VERSION}"
VERSION="${OS_VERSION}"
ID=${OS_ID}
ID_LIKE=debian
HOME_URL="https://www.debian.org/"
EOF

echo "[NetbookOS] Applying filesystem overlay..."
cp -a "$WORK/overlay/." /
chmod +x /usr/local/bin/netbookos-info /usr/local/bin/netbookos-install /usr/local/bin/netbookos-store /usr/local/bin/netbookos-brightness /usr/local/bin/netbookos-youtube /usr/local/bin/netbookos-lite-web /usr/local/bin/netbookos-network /usr/local/bin/netbookos-battery /usr/local/bin/netbookos-netspeed
chmod +x /etc/skel/Desktop/*.desktop || true

echo "[NetbookOS] Installing latest yt-dlp..."
curl -fsSL https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o /usr/local/bin/yt-dlp && chmod +x /usr/local/bin/yt-dlp || true

echo "[NetbookOS] Creating user '${LIVE_USER}'..."
if ! id -u "${LIVE_USER}" >/dev/null 2>&1; then
  useradd -m -s /bin/bash -G sudo,audio,video,netdev,plugdev,cdrom,dip "${LIVE_USER}"
fi
echo "${LIVE_USER}:${LIVE_PASS}" | chpasswd
echo "root:${ROOT_PASS}" | chpasswd

# Ensure /etc/skel configs are applied to the live user
cp -a /etc/skel/. "/home/${LIVE_USER}/"
chown -R "${LIVE_USER}:${LIVE_USER}" "/home/${LIVE_USER}"

# Allow live user passwordless sudo for convenience (optional; can be removed later)
echo "${LIVE_USER} ALL=(ALL) NOPASSWD: ALL" > "/etc/sudoers.d/90-${LIVE_USER}"
chmod 440 "/etc/sudoers.d/90-${LIVE_USER}"

echo "[NetbookOS] Enabling services..."
systemctl enable NetworkManager.service || true
systemctl enable ssh.service || true
systemctl enable lightdm.service || true
systemctl enable acpid.service || true
systemctl enable zramswap.service || true
systemctl enable earlyoom.service || true
systemctl enable fstrim.timer || true

# Disable heavy background timers/services on Intel Atom
systemctl disable apt-daily.timer apt-daily-upgrade.timer man-db.timer ModemManager.service 2>/dev/null || true
systemctl mask apt-daily.service apt-daily-upgrade.service 2>/dev/null || true

echo "[NetbookOS] Configuring Plymouth boot splash & updating initramfs..."
plymouth-set-default-theme -R netbookos || update-initramfs -u -k all

echo "[NetbookOS] Cleaning up caches..."
apt-get autoremove -y
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*
