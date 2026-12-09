# n8n Docker Compose

Managed by CasaOS at `/var/lib/casaos/apps/big-bear-n8n/docker-compose.yml`

Key settings:
- `TZ=Asia/Jakarta`
- `WEBHOOK_URL=https://n8n.raditya.biz.id/`
- `restart: unless-stopped` (both n8n and db-n8n)
- Postgres: `postgres:14.2`
- n8n: `n8nio/n8n:1.102.1`

Backup: `.bak-20260910_145313`
Data: `/DATA/AppData/big-bear-n8n/.n8n/`
