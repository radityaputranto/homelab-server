# System — radityaserver

## Hardware
- **CPU:** Intel Pentium N3710 (4 cores @ 1.6 GHz)
- **RAM:** 3.7 GB total, ~2.1 GB free
- **Disk:** 70 GB SSD, 52 GB free
- **Network:** 1 Gbps Ethernet

## OS
- **Distribution:** Ubuntu 24.04.4 LTS (Noble Numbat)
- **Kernel:** 6.8.0-151-generic
- **Architecture:** x86_64
- **Timezone:** Asia/Jakarta (WIB, UTC+7) — NTP synchronized
- **Auto-shutdown:** Daily 22:00 via `/etc/cron.d/auto-shutdown`

## Network
| Interface | IP | Purpose |
|-----------|-----|---------|
| eth0 | 192.168.0.104/24 | LAN |
| tailscale0 | 100.x.x.x | Tailscale VPN |
| docker0 | 172.17.0.1/16 | Docker bridge |
| lo | 127.0.0.1 | Loopback |

**DNS:** systemd-resolved (127.0.0.53) + Cloudflare (1.1.1.1)

## Systemd Services
| Service | Status | Description |
|---------|--------|-------------|
| casaos.service | active | CasaOS main |
| casaos-app-management.service | active | App mgmt |
| casaos-gateway.service | active | Gateway (port 80) |
| casaos-local-storage.service | active | Local storage |
| casaos-message-bus.service | active | Message bus |
| casaos-user-service.service | active | User mgmt |
| cloudflared.service | active | CF Tunnel (20241→80) |
| cron.service | active | Cron daemon |
| docker.service | active | Docker Engine |
| nmbd.service | active | Samba NetBIOS (139) |
| rclone.service | active | Rclone mount |
| smbd.service | active | Samba SMB (445) |
| sshd.service | active | SSH (22) |
| tailscaled.service | active | Tailscale (41641/udp) |
| 9router.service | enabled, active | AI Gateway (20128) |
| hermes-serve.service | enabled, active | Hermes API (8642) |

## Cron
- **System:** `/etc/cron.d/auto-shutdown` — daily 22:00 shutdown
- **Hermes:** `/root/.hermes/cron/` — jobs.json + executions.db (currently 0 active)

## File System
```
/
├── /root/                    # Root home
│   ├── .hermes/              # Hermes agent config, cron, logs
│   └── homelab-server/       # This repo
├── /opt/data/
│   └── hermes3d/             # Hermes3D source + build
├── /home/raditya/
│   └── photo-review-laravel-vue/  # Laravel app source
├── /var/lib/casaos/apps/     # CasaOS app compose files
│   ├── big-bear-n8n/
│   ├── gallant_thiago/
│   └── hermes/
├── /DATA/AppData/            # CasaOS persistent data
│   └── big-bear-n8n/.n8n/    # n8n workflows, credentials
└── /etc/
    ├── cron.d/auto-shutdown
    ├── systemd/system/9router.service
    ├── systemd/system/hermes-serve.service
    └── timezone → zoneinfo/Asia/Jakarta
```

## Health Checks
```bash
# System
uptime && free -h && df -h /

# Services
systemctl is-active casaos docker tailscaled 9router hermes-serve

# Network
ss -tulpn | grep -E ':22|:80|:139|:445|:5678|:8080|:8081|:18789|:20128|:3000|:41641'

# Tailscale
tailscale status
```

## Known Issues
- Auto-shutdown at 22:00 kills one-shot cron jobs scheduled before boot
- Ports 5678, 8080, 8081, 20128 exposed on 0.0.0.0 (need hardening)
- Antigravity CLI quota exhausted (429, resets ~6 days)
