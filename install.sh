#!/usr/bin/env bash
set -euo pipefail

# Kingdom VPN Hub — Public Panel Installer (Ubuntu 20.04+ / Debian 11+)
# Supports: API Mode ON (3x-ui v3 + Token) or Standalone No-API Mode

RED='\033[0;31m'
GREEN='\033[0;32m'
GOLD='\033[1;33m'
NC='\033[0m'

REPO_BASE="${KINGDOM_PANEL_REPO:-https://raw.githubusercontent.com/yuleang2026/Kingdom-Panel/main}"
INSTALL_DIR="/usr/local/kingdom-panel"
ETC_DIR="/etc/kingdom-panel"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"

if [ "$(id -u)" -ne 0 ]; then
  echo -e "${RED}Please run as root (sudo bash install.sh).${NC}"
  exit 1
fi

echo -e "${GOLD}================================================${NC}"
echo -e "${GOLD}     Kingdom VPN Hub — Panel Installer v1.0     ${NC}"
echo -e "${GOLD}================================================${NC}"

# 1. Install dependencies & Node.js 24 (includes native node:sqlite)
apt-get update -y
apt-get install -y curl unzip ca-certificates gnupg openssl jq ufw

NEED_NODE=1
if command -v node >/dev/null 2>&1; then
  NODE_MAJOR=$(node -v | sed 's/^v//' | cut -d. -f1)
  if [ "${NODE_MAJOR:-0}" -ge 24 ]; then
    NEED_NODE=0
  fi
fi

if [ "$NEED_NODE" -eq 1 ]; then
  echo -e "${GREEN}Installing Node.js 24 LTS...${NC}"
  curl -fsSL https://deb.nodesource.com/setup_24.x | bash -
  apt-get install -y nodejs
fi

# 2. Install Xray-core if not already installed
if ! command -v xray >/dev/null 2>&1; then
  echo -e "${GREEN}Installing Xray-core...${NC}"
  curl -fsSL https://github.com/XTLS/Xray-install/raw/main/install-release.sh -o /tmp/xray-install.sh
  bash /tmp/xray-install.sh install
  rm -f /tmp/xray-install.sh
fi

# 3. Install Kingdom Panel bundle (local-first or public repo release with SHA-256 verification)
mkdir -p "$INSTALL_DIR" "$ETC_DIR"
chmod 700 "$ETC_DIR"
TMP_BUNDLE="${INSTALL_DIR}/kingdom-panel.cjs.tmp"
if [ -n "$SCRIPT_DIR" ] && [ -f "${SCRIPT_DIR}/kingdom-panel.cjs" ]; then
  cp -f "${SCRIPT_DIR}/kingdom-panel.cjs" "$TMP_BUNDLE"
else
  curl -fsSL "${REPO_BASE}/kingdom-panel.cjs" -o "$TMP_BUNDLE"
  TMP_SHA="${INSTALL_DIR}/kingdom-panel.cjs.sha256.tmp"
  if curl -fsSL "${REPO_BASE}/kingdom-panel.cjs.sha256" -o "$TMP_SHA" 2>/dev/null; then
    EXPECTED_HASH="$(awk '{print $1}' "$TMP_SHA")"
    ACTUAL_HASH="$(sha256sum "$TMP_BUNDLE" | awk '{print $1}')"
    rm -f "$TMP_SHA"
    if [ -z "$EXPECTED_HASH" ] || [ "$EXPECTED_HASH" != "$ACTUAL_HASH" ]; then
      rm -f "$TMP_BUNDLE"
      echo -e "${RED}SHA-256 verification failed for kingdom-panel.cjs! Aborting.${NC}"
      exit 1
    fi
    echo -e "${GREEN}Verified SHA-256 checksum for kingdom-panel.cjs.${NC}"
  else
    rm -f "$TMP_SHA"
  fi
fi
chmod 700 "$TMP_BUNDLE"
mv -f "$TMP_BUNDLE" "${INSTALL_DIR}/kingdom-panel.cjs"

# Logrotate for Xray access.log so disk never fills up
cat > /etc/logrotate.d/kingdom-xray <<'LREOF'
/var/log/xray/*.log {
  daily
  rotate 7
  missingok
  notifempty
  compress
  copytruncate
}
LREOF

# 4. Interactive or env configuration
PANEL_PORT="${KINGDOM_PORT:-}"
BASE_PATH="${KINGDOM_BASE_PATH:-}"
API_MODE="${KINGDOM_API_MODE:-}"

if [ -z "$PANEL_PORT" ] && [ -t 0 ]; then
  read -rp "Panel Port [default 2053]: " PANEL_PORT
fi
PANEL_PORT="${PANEL_PORT:-2053}"

if [ -z "$BASE_PATH" ]; then
  RAND_PATH=$(openssl rand -hex 5)
  if [ -t 0 ]; then
    read -rp "Secret Base Path [default /${RAND_PATH}]: " BASE_PATH
  fi
  BASE_PATH="${BASE_PATH:-/${RAND_PATH}}"
fi

if [ -z "$API_MODE" ] && [ -t 0 ]; then
  echo "Select Mode:"
  echo "  1) API ON  (3x-ui v3 API + Token, syncs with Kingdom VPN Hub / bots)"
  echo "  2) No-API  (Standalone VPS Panel only, external API blocked)"
  read -rp "Choose [1/2, default 1]: " API_CHOICE
  if [ "${API_CHOICE:-1}" = "2" ]; then
    API_MODE="0"
  else
    API_MODE="1"
  fi
fi
API_MODE="${API_MODE:-1}"

NODE_BIN="$(command -v node)"
EXISTING_ENV=0
if [ -f "${ETC_DIR}/panel.env" ]; then
  EXISTING_ENV=1
  echo -e "${GREEN}Existing ${ETC_DIR}/panel.env found — preserving credentials and settings.${NC}"
  # shellcheck disable=SC1090
  source "${ETC_DIR}/panel.env"
  PANEL_PORT="${KINGDOM_PORT:-$PANEL_PORT}"
  BASE_PATH="${KINGDOM_BASE_PATH:-$BASE_PATH}"
  API_MODE="${KINGDOM_API_ENABLED:-$API_MODE}"
  INIT_USER="${KINGDOM_INIT_USER:-<preserved>}"
  INIT_PASS="${KINGDOM_INIT_PASS:-<preserved>}"
else
  INIT_USER="kvh_$(openssl rand -hex 3)"
  INIT_PASS="$(openssl rand -base64 12 | tr -dc 'A-Za-z0-9')"
  (
    umask 077
    cat > "${ETC_DIR}/panel.env" <<EOF
NODE_ENV=production
KINGDOM_DB=${ETC_DIR}/panel.db
KINGDOM_PORT=${PANEL_PORT}
KINGDOM_BASE_PATH=${BASE_PATH}
KINGDOM_API_ENABLED=${API_MODE}
KINGDOM_INIT_USER=${INIT_USER}
KINGDOM_INIT_PASS=${INIT_PASS}
EOF
  )
fi

# 5. Create hardened systemd service
cat > /etc/systemd/system/kingdom-panel.service <<EOF
[Unit]
Description=Kingdom VPN Hub Web Panel
After=network.target xray.service

[Service]
Type=simple
EnvironmentFile=${ETC_DIR}/panel.env
ExecStart=${NODE_BIN} ${INSTALL_DIR}/kingdom-panel.cjs
Restart=always
RestartSec=3
PrivateTmp=yes
ProtectHome=yes
ProtectKernelLogs=yes
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable kingdom-panel
systemctl restart kingdom-panel

cat > /usr/local/bin/kingdom-panel-update <<'UPDEOF'
#!/usr/bin/env bash
set -euo pipefail
curl -fsSL https://raw.githubusercontent.com/yuleang2026/Kingdom-Panel/main/install.sh -o /tmp/kvh-install.sh
sed -i 's/\r$//' /tmp/kvh-install.sh
bash /tmp/kvh-install.sh
rm -f /tmp/kvh-install.sh
UPDEOF
chmod +x /usr/local/bin/kingdom-panel-update

SERVER_IP=$(curl -fsS --max-time 5 https://ipv4.icanhazip.com 2>/dev/null || hostname -I | awk '{print $1}')
echo -e "${GOLD}================================================${NC}"
echo -e "${GREEN}Kingdom VPN Hub Panel $([ "$EXISTING_ENV" -eq 1 ] && echo 'Updated' || echo 'Installed') Successfully!${NC}"
echo -e "Access URL : http://${SERVER_IP}:${PANEL_PORT}${BASE_PATH}"
if [ "$EXISTING_ENV" -eq 0 ]; then
  echo -e "Username   : ${INIT_USER}"
  echo -e "Password   : ${INIT_PASS}"
fi
echo -e "API Mode   : $([ "$API_MODE" = "1" ] && echo 'ON (3x-ui v3 + Bearer Token)' || echo 'OFF (Standalone No-API)')"
echo -e "${GOLD}================================================${NC}"
