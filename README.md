<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/panel-sidebar.svg">
  <source media="(prefers-color-scheme: light)" srcset="assets/panel-docs-light.svg">
  <img alt="Kingdom Panel" src="assets/panel-sidebar.svg" width="340" />
</picture>

<br /><br />

**Official Multi-Protocol Xray & VPS Control Panel by [Kingdom VPN Hub](https://kingdomvpnhub.online)**  
Engineered for high-reliability VPN operations, dual API / Standalone security, and clean bilingual (ខ្មែរ / EN) management.

![Version](https://img.shields.io/badge/version-1.0.0-b98a35?style=flat-square)
![Node.js](https://img.shields.io/badge/Node.js-24%2B-0f1f44?style=flat-square&logo=node.js&logoColor=ddb563)
![OS](https://img.shields.io/badge/OS-Ubuntu%2020.04%2B%20%7C%20Debian%2011%2B-0f1f44?style=flat-square&logo=linux&logoColor=ddb563)
![API](https://img.shields.io/badge/API-3x--ui%20v3%20Compatible-b98a35?style=flat-square)
[![Website](https://img.shields.io/badge/Website-kingdomvpnhub.online-0f1f44?style=flat-square)](https://kingdomvpnhub.online)
[![Telegram](https://img.shields.io/badge/Telegram-%40Kingdom__VPN__Hub-0f1f44?style=flat-square&logo=telegram&logoColor=ddb563)](https://t.me/Kingdom_VPN_Hub)

[Quick Install](#quick-install) · [Features](#features) · [Dual Mode](#dual-mode-api-on-vs-no-api) · [API Reference](#api-reference-3x-ui-v3-compatible) · [Subscriptions](#subscription-formats) · [VPS Management](#vps-management)

</div>

---

> **Built by Kingdom VPN Hub** — Designed as a self-contained, zero-dependency production control panel for managing multi-protocol Xray nodes, client subscriptions, and VPS tunnels with full `3x-ui` v3 API compatibility.

## Quick Install

Supported operating systems: **Ubuntu 20.04+** and **Debian 11+** (root access required).  
The installer automatically checks/installs **Node.js 24 LTS** (native `node:sqlite`), **Xray-core**, generates secure random credentials and a secret base path, and configures a `systemd` service.

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/yuleang2026/Kingdom-Panel/main/install.sh)
```

### Non-Interactive Install

```bash
# API Mode ON (3x-ui v3 API + Scoped Bearer Token enabled)
KINGDOM_PORT=2053 KINGDOM_BASE_PATH=/mypanel KINGDOM_API_MODE=1 \
  bash <(curl -fsSL https://raw.githubusercontent.com/yuleang2026/Kingdom-Panel/main/install.sh)

# Standalone No-API Mode (all external /panel/api/* endpoints return 403)
KINGDOM_PORT=2053 KINGDOM_BASE_PATH=/mypanel KINGDOM_API_MODE=0 \
  bash <(curl -fsSL https://raw.githubusercontent.com/yuleang2026/Kingdom-Panel/main/install.sh)
```

| Environment Variable | Default | Description |
| :--- | :--- | :--- |
| `KINGDOM_PORT` | `2053` | Listening port for the web panel |
| `KINGDOM_BASE_PATH` | random `/10-chars` | Secret URL prefix to hide the login page |
| `KINGDOM_API_MODE` | `1` | `1` = API ON (`3x-ui` v3), `0` = No-API Standalone (`403`) |

---

## Features

| Category | Capabilities |
| :--- | :--- |
| **Protocols & Core** | VLESS (`WS`, `gRPC`, `TCP REALITY Vision`), VMess, Trojan, Shadowsocks, WireGuard (`peers` schema), Hysteria2 (`hysteria2.json` export), native **X25519 Keygen** |
| **Inbound & Client Ops** | Full Add / **Edit** / Toggle / Delete for both inbounds and clients (preserves UUID & traffic counters on rename), bulk client creation, **Custom 1-Click Presets**, quota & expiry auto-disable |
| **1-Click Migration** | Built-in **Import from 3x-ui & compatible panels** tool pulls remote inbounds & clients directly over API while safely skipping duplicate ports |
| **Routing & Outbounds** | Editable **Xray Outbounds JSON** (WARP / Proxy / Freedom) and **Routing Rules JSON** directly from Settings |
| **Security & Auth** | Optional **2FA (TOTP Authenticator)** login with QR setup, CSRF protection, loopback-safe rate limiting, `0600`/`0700` file permissions, scoped Bearer tokens |
| **Live IP Control** | Real-time online IP detection from Xray `access.log` with `Online (N IP)` badges and automatic excess-IP dropping via `iptables` / `ip6tables` |
| **Tunnel & VPS Stack** | Manage `SSH/WS`, `OpenVPN/FastDNS`, `UDP Custom`, `Dropbear`, `Nginx`, `HAProxy`, `Fail2Ban`, and persistent **TCP BBR** (`/etc/sysctl.d/`) |
| **DNS, TLS & Backups** | **Cloudflare Auto-DNS** (`A` record upsert), **TLS Cert issuance** (`acme.sh` / OpenSSL) with **HTTPS hot-reload**, Telegram login/quota alerts, **WAL-safe SQLite backups**, and **Auto-Backup / Auto-Reboot scheduler** |
| **UI & Localization** | **Royal Navy & Champagne Gold** dark/light themes, responsive desktop & mobile layout, **Khmer & English** (`ខ្មែរ` / `EN`) switching |

---

## Dual Mode (`API ON` vs `No-API`)

Switch anytime from the **API & Tokens** page or during installation:

| Capability | `API ON` (`3x-ui` v3) | `No-API Standalone` |
| :--- | :---: | :---: |
| Web Dashboard & Login | Enabled | Enabled |
| `/panel/api/*` & `/xui/API/*` | Enabled | Blocked (`403`) |
| Programmatic `/login` | Enabled | Blocked (`403`) |
| Scoped Bearer Tokens (`read` / `*`) | Enabled | Blocked (`403`) |
| OpenAPI 3.0 Spec | Enabled | Blocked (`403`) |
| Client Subscription Links (`/sub/<id>`) | Enabled | Enabled |

---

## API Reference (3x-ui v3 Compatible)

Authenticate using either a **Scoped Bearer Token** (`Authorization: Bearer kvh_...`) or a session cookie from `POST <basePath>/login`.  
Interactive schema is served live at: `GET <basePath>/panel/api/openapi.json`.

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `POST` | `/login` | Authenticate with username & password to receive session cookie |
| `GET` | `/panel/api/inbounds/list` | List all inbounds with hydrated `clientStats` |
| `GET` | `/panel/api/inbounds/get/:id` | Fetch a single inbound by ID |
| `POST` | `/panel/api/inbounds/add` | Create inbound |
| `POST` | `/panel/api/inbounds/update/:id` | Update inbound settings or stream settings |
| `POST` | `/panel/api/inbounds/setEnable/:id` | Toggle inbound enabled state |
| `POST` | `/panel/api/inbounds/del/:id` | Delete inbound |
| `POST` | `/panel/api/inbounds/addClient` | Add client(s) to an inbound |
| `POST` | `/panel/api/inbounds/updateClient/:id` | Update client by UUID/password/email |
| `POST` | `/panel/api/inbounds/:id/delClient/:clientId` | Remove client by UUID/password |
| `POST` | `/panel/api/inbounds/:id/delClientByEmail/:email` | Remove client by email |
| `GET` | `/panel/api/inbounds/getClientTraffics/:email` | Read traffic stats for one client by email |
| `GET` | `/panel/api/inbounds/getClientTrafficsById/:id` | Read traffic stats by UUID/password |
| `POST` | `/panel/api/inbounds/:id/resetClientTraffic/:email` | Reset a single client's counters |
| `POST` | `/panel/api/inbounds/resetAllTraffics` | Reset all inbound & client counters |
| `POST` | `/panel/api/inbounds/resetAllClientTraffics/:id` | Reset counters for one inbound |
| `POST` | `/panel/api/inbounds/clientIps/:email` | List active client IPs |
| `POST` | `/panel/api/inbounds/clearClientIps/:email` | Clear stored client IPs |
| `POST` | `/panel/api/inbounds/onlines` | List currently online client emails |
| `POST` | `/panel/api/inbounds/delDepletedClients/:id` | Remove disabled, expired, or over-quota clients |
| `GET` | `/panel/api/inbounds/createbackup` | Checkpoint SQLite WAL and trigger backup |

Legacy `/xui/API/*` routes are automatically aliased to the same handlers.

---

## Subscription Formats

Every client receives a unified subscription URL served at `<basePath>/sub/<subId>` (or `/sub/<subId>`):

| Format | Query / User-Agent | Output |
| :--- | :--- | :--- |
| **Branded Web Page** | Browser (`Accept: text/html`) | Dark/gold QR page (offline SVG V1–V10) + 1-tap `V2Box`, `Shadowrocket`, `v2rayNG`, `Hiddify` links |
| **Base64 URI List** | `V2Box`, `Shadowrocket`, `v2rayNG`, `Hiddify` | Base64-encoded node URIs + `Subscription-Userinfo` header |
| **Clash / Mihomo** | `?format=clash` or `UA: clash/mihomo/stash` | Ready-to-import YAML profile |
| **Sing-box** | `?format=singbox` or `UA: sing-box/sfa/sfi` | Ready-to-import JSON outbounds config |

---

## VPS Management

```bash
# Check service status
systemctl status kingdom-panel

# Restart panel
systemctl restart kingdom-panel

# View live logs
journalctl -u kingdom-panel -f

# View generated credentials & port
cat /etc/kingdom-panel/panel.env

# Update panel bundle to latest release
curl -fsSL https://raw.githubusercontent.com/yuleang2026/Kingdom-Panel/main/install.sh | bash
```

### Installed Paths

| Path | Permission | Purpose |
| :--- | :---: | :--- |
| `/usr/local/kingdom-panel/kingdom-panel.cjs` | `0700` | Single obfuscated runtime bundle (zero external `npm` deps) |
| `/etc/kingdom-panel/panel.env` | `0600` | Port, secret base path, API mode, initial credentials |
| `/etc/kingdom-panel/panel.db` | `0600` | SQLite WAL database (settings, inbounds, clients, tokens, audit logs) |
| `/etc/kingdom-panel/certs/<domain>/` | `0700` | TLS certificate & private key storage |
| `/usr/local/etc/xray/config.json` | `0600` | Compiled Xray-core configuration |

---

## Security & Distribution

- This repository distributes the **protected single-file production release** (`kingdom-panel.cjs`), installer (`install.sh`), and documentation (`README.md`). Editable source code is kept private.
- Enable **2FA (TOTP)** and switch `API Mode` to **No-API** if you do not integrate external websites or bots.
- Always run the panel behind HTTPS (issue a certificate directly in **Settings → Issue SSL Cert** or place behind a reverse proxy / Cloudflare Tunnel).

---

<div align="center">

**Kingdom Panel** — Crafted by **[Kingdom VPN Hub](https://kingdomvpnhub.online)**  
Website: [kingdomvpnhub.online](https://kingdomvpnhub.online) · Support & Updates: [@Kingdom_VPN_Hub](https://t.me/Kingdom_VPN_Hub)

</div>
