# Security — radityaserver

## Network Exposure (Current)
| Port | Bind | Service | Risk | Hardening Status |
|------|------|---------|------|------------------|
| 22 | `0.0.0.0` | SSH | High | ⚠️ need key-only, fail2ban |
| 80 | `0.0.0.0` | CasaOS | Medium | ⚠️ need bind → 127.0.0.1 |
| 139 | `0.0.0.0` | Samba NetBIOS | High | ⚠️ need bind → 127.0.0.1 |
| 445 | `0.0.0.0` | Samba SMB | High | ⚠️ need bind → 127.0.0.1 |
| 5678 | `0.0.0.0` | n8n | High | ⚠️ bind → 127.0.0.1 + tunnel |
| 8080 | `0.0.0.0` | Web Raditya | Medium | ⚠️ need bind → 127.0.0.1 |
| 8081 | `0.0.0.0` | Photo Review | Medium | ⚠️ need bind → 127.0.0.1 |
| 9119 | — | Hermes dashboard | — | Not running |
| 18789 | `127.0.0.1` | Hermes Adapter | Low | ✅ local only |
| 20128 | `0.0.0.0` | 9router | Medium | ⚠️ bind → 127.0.0.1 |
| 3000 | `127.0.0.1` | Hermes3D | — | ✅ local only |
| 41641/udp | `0.0.0.0` | Tailscale | Low | ✅ VPN |
| 5432 | internal | Postgres | — | ✅ internal only |
| 3306 | internal | MySQL | — | ✅ internal only |
| 9000 | internal | php-fpm | — | ✅ internal only |

## Quick Fixes for Hardening
```bash
# Bind localhost for public-facing services
# Example: n8n compose
sed -i 's/.*:5678/127.0.0.1:5678/' /var/lib/casaos/apps/big-bear-n8n/docker-compose.yml
docker compose -f /var/lib/casaos/apps/big-bear-n8n/docker-compose.yml up -d --force-recreate

# Samba config
sed -i 's\$allow hosts = \$allow hosts = 127.0.0.1/8 192.168.0.1/24' /etc/samba/smb.conf
```

## Access Control

### CasaOS
- **URL:** `https://192.168.0.104` (LAN only)
- **Auth:** Built-in CasaOS auth

### n8n
- **URL:** `https://n8n.raditya.biz.id` (Cloudflare Tunnel)
- **Auth:** Cloudflare Access or n8n basic (currently Cloudflare)

### Web Raditya
- **URL:** `http://192.168.0.104:8080` (LAN)
- **Auth:** None (needs auth)

### Photo Review
- **URL:** `http://192.168.0.104:8081` (LAN)
- **Auth:** Laravel auth (needs audit)

### Hermes3D
- **URL:** `https://radityaserver.tail33e23f.ts.net/office` (Tailscale confirmed)
- **Auth:** Cookie `studio_access` (HttpOnly, Secure, SameSite=Lax, 30d)
- **JWT Not Used:** Cookie-based session

### Samba
- **URL:** `smb://radityaserver` or `smb://192.168.0.104`
- **Auth:** Linux user accounts (PAM)

## Encryption

### Tailscale
- **Protocol:** WireGuard on top of UDP 41641
- **Auth:** Tailscale account (radityastorage1@gmail.com)
- **Access:** Authorized only via tailnet member

### Cloudflare Tunnel
- **Binary:** `cloudflared` (service `cloudflared.service`)
- **Port:** 20241 → 80 (CasaOS)
- **Auth:** Cloudflare account + Tunnel credentials

### HTTPS
- **Certificates:** Managed by Tailscale Serve (ACM for domain)
- **Hardware:** No (TLS 1.3, AES-256-GCM)

## Authentication Secrets

### Base64 Tokens
- **Hermes3D:** `STUDIO_ACCESS_TOKEN` = 64-char hex, stored in `.env` and `/proc/1/environ`
- **Hermes API:** `api_server_key` in `/root/.hermes/config.yaml` (masked)
- **Adapter:** `HERMES_API_KEY` (masked) → stored in systemd env and env file

### Exposed Secrets (TODO)
- [ ] Rotate `STUDIO_ACCESS_TOKEN` (currently same as login key)
- [ ] Rotate `HERMES_API_KEY`
- [ ] Remove `api_server_key` from chat logs
- [ ] Bind ports, avoidExpose `privilege-postgresql...` logs

## Logging & Monitoring

### System Logs
- **Location:** `/var/log/syslog`, `/var/log/auth.log`
- **Rotation:** systemd-journald with 30-day retention

### Application Logs
- **CasaOS:** No clear log location (managed UI)
- **n8n:** `/DATA/AppData/big-bear-n8n/.n8n/` + stdout
- **hermes-adapter:** `/opt/data/hermes3d-logs/hermes-adapter.log`
- **docker:** `docker logs <container>`

### Audit
- **SSH:** Available via `/var/log/auth.log` (fail2ban can monitor)
- **Samba:** `/var/log/samba/` (log.smbd, log.nmbd)
- **Security events:** Limited (no intrusion detection yet)

## Fail2ban (TODO)
- [ ] Install `fail2ban`
- [ ] Create profiles for SSH, n8n, web apps
- [ ] Configure bantime, maxretry, findtime

## Best Practices (TODO)
- [ ] Disable password SSH login (use key-only)
- [ ] Rotate secret tokens quarterly
- [ ] Enable app-level auth (Laravel, n8n, CasaOS)
- [ ] Rate-limit 9router API (local only, optional)
- [ ] Firewall: Configure `ufw` or `iptables` to allow only needed ports

## Known Vulnerabilities
- [ ] Several ports (`5678`, `8080`, `8081`, `20128`) exposed to `0.0.0.0` without auth
- [ ] Samba exposed to LAN with weak config
- [ ] No fail2ban or firewall enforcement
- [ ] Secret tokens visible in logs and systemd dump
