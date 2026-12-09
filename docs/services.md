# Services — systemd & Background Processes

## Systemd Services

### 9router.service
- **File:** `/etc/systemd/system/9router.service`
- **Binary:** `/usr/local/bin/9router`
- **Port:** 20128 (OpenAI-compatible `/v1`)
- **Models:** 58 (Cloudflare, Nvidia, OctoMetrics, Mee.Future)
- **Config:** `Type=simple`, `Restart=always`, `WorkingDirectory=/root`
- **Cmd:** `9router -n -l --skip-update`
- **Status:** ✅ enabled, active

### hermes-serve.service
- **File:** `/etc/systemd/system/hermes-serve.service`
- **Binary:** `hermes` (via PATH)
- **Port:** 8642 (OpenAI-compatible `/v1`)
- **Env:** `HERMES_DASHBOARD_SESSION_TOKEN` from `/root/.hermes/.env`
- **Cmd:** `hermes serve --host 127.0.0.1 --port 8642 --skip-build`
- **Depends:** None (standalone)
- **Status:** ✅ enabled, active

### CasaOS Services (managed by CasaOS)
| Service | Description |
|---------|-------------|
| casaos.service | Main |
| casaos-app-management.service | App management |
| casaos-gateway.service | Gateway (port 80) |
| casaos-local-storage.service | Local storage |
| casaos-message-bus.service | Message bus |
| casaos-user-service.service | User management |

### Other System Services
| Service | Port | Description |
|---------|------|-------------|
| cloudflared.service | 20241→80 | Cloudflare Tunnel |
| cron.service | — | Cron daemon |
| docker.service | — | Docker Engine |
| nmbd.service | 139 | Samba NetBIOS |
| rclone.service | — | Rclone mount |
| smbd.service | 445 | Samba SMB |
| sshd.service | 22 | SSH |
| tailscaled.service | 41641/udp | Tailscale VPN |

## Background Processes (non-systemd)

### hermes-adapter
- **Type:** npm/node process
- **Port:** 18789 (WebSocket)
- **Command:** `npm run hermes-adapter` in `/opt/data/hermes3d`
- **Env:**
  - `HERMES_API_URL=http://127.0.0.1:8642`
  - `HERMES_API_KEY=<from config.yaml>`
  - `HERMES_ADAPTER_PORT=18789`
  - `HERMES_MODEL=hermes-combo`
- **Purpose:** WebSocket gateway for Hermes3D → forwards to Hermes API
- **Log:** `/opt/data/hermes3d-logs/hermes-adapter.log`
- **Status:** ✅ Running (needs systemd service for persistence)

### hermes-agent (this session)
- **Type:** Hermes CLI process
- **Model:** `hermes-combo` via custom provider
- **Provider:** `http://127.0.0.1:20128/v1` (9router)
- **Purpose:** Chat agent interface

## Service Management

```bash
# Systemd
systemctl status 9router hermes-serve
systemctl restart 9router hermes-serve
journalctl -u 9router -f

# Background processes
ps aux | grep -E 'hermes-adapter|hermes-agent'
pkill -f hermes-adapter
cd /opt/data/hermes3d && { HERMES_API_URL=... npm run hermes-adapter & }

# Logs
tail -f /opt/data/hermes3d-logs/hermes-adapter.log
```

## Startup Order
```
1. docker.service
2. 9router.service (depends on network)
3. hermes-serve.service (depends on 9router)
4. hermes-adapter (depends on hermes-serve:8642)
5. docker compose up hermes3d (depends on hermes-adapter:18789)
6. tailscale serve --https=443 http://127.0.0.1:3000
```

## Missing Systemd Services (TODO)
- [ ] `hermes-adapter.service` — currently background npm, should be systemd
