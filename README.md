# Homelab Server — radityaserver

**Hostname:** `radityaserver`  
**OS:** Ubuntu 24.04.4 LTS  
**IP LAN:** `192.168.0.104`  
**Tailscale:** `radityaserver.tail33e23f.ts.net`  
**Timezone:** Asia/Jakarta (UTC+7)  
**Auto-shutdown:** 22:00 daily

**Specs:**
- CPU: Intel Pentium N3710 (4c @ 1.6 GHz)
- RAM: 3.7 GB
- Disk: 70 GB (52 GB free)

## Overview

Small homelab with CasaOS for app management, Docker for containers, and custom tools for AI/automation.

**Categories:**
- ⚙️ [System](docs/system.md) — systemd, networking, hardware
- 🐳 [Containers](docs/containers.md) — Docker apps (n8n, Hermes3D, photo-review)
- 🚀 [Services](docs/services.md) — systemd background services (9router, hermes-adapter)
- 🔑 [AI & Automation](docs/ai-automation.md) — Hermes, Antigravity, 9router
- 🔐 [Security](docs/security.md) — Tailscale, Cloudflare, port hardening

**Quick Links:**
- [CasaOS UI](https://192.168.0.104)
- [n8n](https://n8n.raditya.biz.id)
- [Web Raditya](http://192.168.0.104:8080)
- [Photo Review](http://192.168.0.104:8081)
- [Hermes3D Office](https://radityaserver.tail33e23f.ts.net/office)

## Status

| Item | Status |
|------|--------|
| OS & Kernel | ✅ Up to date |
| Systemd Services | ✅ All active |
| Docker | ✅ Running |
| CasaOS | ✅ Main dashboard |
| Tailscale | ✅ Connected |
| Cloudflare Tunnel | ✅ rclone → 80 |
| n8n + Postgres | ✅ Running |
| Hermes3D | ✅ WS gateway via adapter |
| 9router AI Gateway | ✅ Running |
| hermes-adapter | ✅ Running |
| Photo Review (Laravel) | ✅ Running |
| Auto-shutdown | ✅ 22:00 daily |

## Getting Started

### SSH
```bash
ssh root@192.168.0.104
ssh root@radityaserver.tail33e23f.ts.net
```

### Port Summary
| Port | Service | Bind | Notes |
|------|---------|------|-------|
| 22 | SSH | 0.0.0.0 | ⚠️ need hardening |
| 80 | CasaOS | 0.0.0.0 | ⚠️ need hardening |
| 139/445 | Samba | 0.0.0.0 | ⚠️ need hardening |
| 5678 | n8n | 0.0.0.0 | ⚠️ bind → 127.0.0.1 + tunnel |
| 8080 | Web Raditya | 0.0.0.0 | ⚠️ need hardening |
| 8081 | Photo Review | 0.0.0.0 | ⚠️ need hardening |
| 9119 | Hermes dashboard | – | Not running (use adapter) |
| 18789 | Hermes Adapter | 127.0.0.1 | ✅ WS gateway |
| 20128 | 9router | 0.0.0.0 | ⚠️ bind → 127.0.0.1 |
| 3000 | Hermes3D | 127.0.0.1 | ✅ Tailscale HTTPS |
| 41641/UDP | Tailscale | 0.0.0.0 | ✅ VPN |

⚠️ Ports marked `0.0.0.0` need hardening (bind to `127.0.0.1` or use Tailscale/Cloudflare tunnel).

## Common Commands

```bash
# List running services
systemctl list-units --type=service --state=running

# Check Docker containers
docker ps

# View logs
journalctl -u <service> -f
docker logs <container> -f

# Restart service
sudo systemctl restart <service>

# Backup compose
docker compose cp docker-compose.yml docker-compose.yml.bak

# View disk usage
df -h
du -sh /* | sort -hr
```

## Commit & Push

```bash
git clone https://github.com/radityaputranto/homelab-server.git
cd homelab-server

# Structure:
# ├── README.md
# ├── docs/
# │   ├── system.md
# │   ├── containers.md
# │   ├── services.md
# │   ├── ai-automation.md
# │   └── security.md
# ├── config/
# └── scripts/

git add -A
git commit -m "Update homelab documentation"
git push origin main
```

---

*Generated: 2026-12-08*  
*Last updated: 2026-12-08 WIB*
