# Containers — radityaserver

## Running Containers

| Name | Image | Status | Ports | Compose Path |
|------|-------|--------|-------|--------------|
| `hermes3d` | `hermes3d:latest` | Up | `127.0.0.1:3000→3000` | `/opt/data/hermes3d/docker-compose.yml` |
| `n8n` | `n8nio/n8n:1.102.1` | Up | `0.0.0.0:5678→5678` | `/var/lib/casaos/apps/big-bear-n8n/docker-compose.yml` |
| `db-n8n` | `postgres:14.2` | Up (healthy) | `5432` (internal) | same |
| `gallant_thiago-main_app-1` | `nginx:alpine` | Up | `0.0.0.0:8080→80` | `/var/lib/casaos/apps/gallant_thiago/docker-compose.yml` |
| `photo-review-laravel-vue-web-1` | `nginx:alpine` | Up | `0.0.0.0:8081→80` | `/home/raditya/photo-review-laravel-vue/docker-compose.prod.yml` |
| `photo-review-laravel-vue-app-1` | `fotoapp-prod:latest` | Up | `9000` (internal) | same |
| `photo-review-laravel-vue-db-1` | `mysql:8.0` | Up (healthy) | `3306,33060` (internal) | same |

## CasaOS Managed Apps

### big-bear-n8n
- **Path:** `/var/lib/casaos/apps/big-bear-n8n/`
- **Services:** n8n + postgres (db-n8n)
- **Env:** `TZ=Asia/Jakarta`, `WEBHOOK_URL=https://n8n.raditya.biz.id/`, `restart: unless-stopped`
- **Backup:** `.bak-20260910_145313`
- **Data:** `/DATA/AppData/big-bear-n8n/.n8n/`

### gallant_thiago
- **Path:** `/var/lib/casaos/apps/gallant_thiago/`
- **Service:** nginx static site (Web Raditya)
- **Port:** 8080
- **Backup:** `.bak-20260910_145313`

### hermes
- **Path:** `/var/lib/casaos/apps/hermes/`
- **Status:** Placeholder, not running

## Custom Builds

### hermes3d
- **Source:** `/opt/data/hermes3d/` (commit `beb7629`)
- **Dockerfile:** Multi-stage (Node 20 alpine builder → Node 20 alpine runner)
- **Config:** `output: standalone`, `turbopack: false`
- **Network:** `host` mode
- **Memory limit:** 768 MB
- **Volume:** `./data/studio:/root/.hermes/hermes3d` (rw)
- **Env:** `HERMES3D_KEYS`, `STUDIO_ACCESS_TOKEN`, `HERMES3D_GATEWAY_URL`, `HERMES3D_ADAPTER_TYPE=hermes-agent`

### photo-review-laravel-vue
- **Source:** `/home/raditya/photo-review-laravel-vue/`
- **Compose:** `docker-compose.prod.yml`
- **Services:** nginx (web), php-fpm (app), mysql (db)
- **Ports:** 8081 (nginx), 9000 (php-fpm internal), 3306 (mysql internal)

## Commands
```bash
# List all
docker ps -a

# Logs
docker logs hermes3d -f
docker logs n8n -f

# Restart
docker restart hermes3d
docker compose -f /var/lib/casaos/apps/big-bear-n8n/docker-compose.yml restart

# Recreate with new env
docker compose -f /var/lib/casaos/apps/big-bear-n8n/docker-compose.yml up -d

# Cleanup
docker system prune -f
```
