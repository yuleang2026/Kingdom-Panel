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
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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
  bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install -u root
fi

# 3. Install Kingdom Panel bundle (local-first or public repo release)
mkdir -p "$INSTALL_DIR" "$ETC_DIR"
chmod 700 "$ETC_DIR"
if [ -f "${SCRIPT_DIR}/kingdom-panel.cjs" ]; then
  cp -f "${SCRIPT_DIR}/kingdom-panel.cjs" "${INSTALL_DIR}/kingdom-panel.cjs"
else
  curl -fsSL "${REPO_BASE}/kingdom-panel.cjs" -o "${INSTALL_DIR}/kingdom-panel.cjs"
fi
chmod 700 "${INSTALL_DIR}/kingdom-panel.cjs"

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

INIT_USER="kvh_$(openssl rand -hex 3)"
INIT_PASS="$(openssl rand -base64 12 | tr -dc 'A-Za-z0-9')"
NODE_BIN="$(command -v node)"

cat > "${ETC_DIR}/panel.env" <<EOF
NODE_ENV=production
KINGDOM_DB=${ETC_DIR}/panel.db
KINGDOM_PORT=${PANEL_PORT}
KINGDOM_BASE_PATH=${BASE_PATH}
KINGDOM_API_ENABLED=${API_MODE}
KINGDOM_INIT_USER=${INIT_USER}
KINGDOM_INIT_PASS=${INIT_PASS}
EOF
chmod 600 "${ETC_DIR}/panel.env"

# 5. Create systemd service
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

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now kingdom-panel

SERVER_IP=$(curl -sS ipv4.icanhazip.com || hostname -I | awk '{print $1}')
echo -e "${GOLD}================================================${NC}"
echo -e "${GREEN}Kingdom VPN Hub Panel Installed Successfully!${NC}"
echo -e "Access URL : http://${SERVER_IP}:${PANEL_PORT}${BASE_PATH}"
echo -e "Username   : ${INIT_USER}"
echo -e "Password   : ${INIT_PASS}"
echo -e "API Mode   : $([ "$API_MODE" = "1" ] && echo 'ON (3x-ui v3 + Bearer Token)' || echo 'OFF (Standalone No-API)')"
echo -e "${GOLD}================================================${NC}"
