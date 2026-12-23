# Kingdom Panel — Xray/3x-ui & Tunnel Web Panel (Public Release)

Modern, dark/light branded **Xray & Tunnel Web Panel** compatible with `3x-ui` v3:
- **Dual Mode (`API ON` vs `No-API Standalone`)**: Full `3x-ui` v3 REST API + Scoped Bearer Tokens + OpenAPI 3.0, or lock external APIs down (`403`) for standalone VPS use.
- **Full Protocol & Inbound Management**: VLESS (WS / gRPC / TCP REALITY), VMess, Trojan, Shadowsocks, WireGuard (`peers`), Hysteria2 (`hysteria2.json`), **Edit Inbound / Client**, Bulk Clients, **Custom 1-Click Presets**, Native X25519 Keygen, and **1-Click Import** from existing `3x-ui` / `MKGNPC` panels.
- **Routing, Outbounds & Security**: Custom Xray Routing & Outbounds JSON editor (WARP / Proxy / Freedom), **2FA (TOTP Authenticator)** login, CSRF protection, rate limiting, `0600` secret file permissions, and **Live Online IPs + IP-limit auto-kick**.
- **Built-in Branded Subscription Pages**: Offline QR SVG (V1–V10), `V2Box` / `Shadowrocket` / `v2rayNG` / `Hiddify` Base64 & HTML links, plus **Clash YAML** (`?format=clash`) and **Sing-box JSON** (`?format=singbox`).
- **Unified Tunnel, DNS & Backups**: Control SSH/WS, OpenVPN/FastDNS, UDP Custom, Dropbear, HAProxy, Nginx, Fail2Ban, persistent BBR, Cloudflare Auto-DNS, TLS Cert + Hot-Reload, Telegram Login/Quota alerts, and WAL-safe DB Auto-Backup / Auto-Reboot scheduler.
- **Light & Dark Mode · Khmer & English UI** (`ខ្មែរ` / `EN`).

## Quick Install (Ubuntu 20.04+ / Debian 11+)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/yuleang2026/Kingdom-Panel/main/install.sh)
```

### Non-Interactive Install Options

```bash
KINGDOM_PORT=2053 KINGDOM_BASE_PATH=/mypanel KINGDOM_API_MODE=1 \
  bash <(curl -fsSL https://raw.githubusercontent.com/yuleang2026/Kingdom-Panel/main/install.sh)
```

- Set `KINGDOM_API_MODE=1` for **API ON** (`3x-ui` v3 + Scoped Bearer Token).
- Set `KINGDOM_API_MODE=0` for **No-API Standalone** mode (external APIs return `403`).
- Source code is protected in this public distribution (`kingdom-panel.cjs` single obfuscated bundle).
