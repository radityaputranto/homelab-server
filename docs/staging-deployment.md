# Staging Deployment — Docker Compose

## Overview
Staging apps are deployed in isolated Docker Compose environments under `/opt/apps/<app-name>/`. All services run with memory limits and bind to `127.0.0.1`, with exposure via Tailscale Serve for HTTPS.

## Architecture

```
/opt/apps/
├── template/                 # Base template for new staging apps
│   ├── README.md
│   ├── .env.example
│   ├── docker-compose.yml
│   ├── docker-compose.simple.yml
│   └── Dockerfile
├── n8n/                      # Already deployed (managed by CasaOS)
├── hermes3d/                 # Already deployed (managed separately)
├── photo-review/             # Already deployed (managed separately)
└── <app-name>/               # New staging app (to add)
    ├── docker-compose.yml
    ├── .env
    └── README.md
```

## Deployment Flow

1. **Clone template**:
```bash
cp -r /opt/apps/template /opt/apps/my-app
cd /opt/apps/my-app
```

2. **Configure environment**:
```bash
cp .env.example .env
nano .env  # Fill staging values
```

3. **Start services**:
```bash
docker compose up -d
```

4. **Verify**:
```bash
docker compose ps
curl http://127.0.0.1:${APP_PORT}/health
```

## Service Templates

### Full Stack (with DB and Redis)
Use `docker-compose.yml` with postgres, redis, and app service.

**Stack components:**
- `app` — Main application container
- `db` — PostgreSQL 15
- `redis` — Redis 7 (with AOF persistence)

**Memory limits:**
- app: 512 MB, 1 CPU
- db: 512 MB, 1 CPU
- redis: 256 MB

### Minimal Stack (no DB/Redis)
Use `docker-compose.simple.yml` for apps that don’t need persistent storage.

## Networking

### Isolated per App
Each app uses its own bridge network `app-net`:
```yaml
networks:
  app-net:
    driver: bridge
```

### Shared Staging Network (Optional)
For apps that share DB/Redis:
```yaml
networks:
  staging-net:
    external: true
    name: staging-net
```

**Create shared network:**
```bash
docker network create staging-net
```

## Security

### Port Binding
- **ALL services bind to `127.0.0.1` only**
- No direct exposure on `0.0.0.0`
- Use Tailscale Serve for HTTPS termination:
```bash
tailscale serve --bg --https=443 http://127.0.0.1:${APP_PORT}
```

### Secrets Management
- Keep sensitive data in `.env` (not committed)
- Use `.env.example` for template
- Avoid logging or committing secrets

Example `.env.example`:
```bash
# .env.example
POSTGRES_PASSWORD=changeme
REDIS_PASSWORD=changeme
API_KEY=your-staging-api-key
JWT_SECRET=$(openssl rand -hex 32)
```

## Health Checks

All services have health checks. Use them in monitoring:
```bash
# Check health
docker inspect my-app-app --format='{{.State.Health.Status}}'

# Manual health test
curl http://127.0.0.1:${APP_PORT}/health
```

## Updates & Rollback

### Update (dev workflow)
```bash
cd /opt/apps/my-app
# - Update code
# - Rebuild or pull new image
docker compose pull && docker compose up -d --force-recreate
```

### Rollback
```bash
cd /opt/apps/my-app
docker compose down

# Option 1: Use stable compose file
docker compose -f docker-compose.stable.yml up -d

# Option 2: Revert to previous tag
docker compose pull my-app:stable-20251210
docker compose up -d
```

## Automation

### Auto-start on Boot
All compose files use `restart: unless-stopped`. Services auto-restart if crashed.

### Auto-detect Apps (restart-services.sh)
The included script (`scripts/restart-services.sh`) automatically detects all apps in `/opt/apps/*/` and restarts them in the correct order:
```bash
/opt/homelab/hooks/before-restart && \
rm -f /opt/apps/*/app.pid && \
for app_dir in /opt/apps/*/; do
    (cd "$app_dir" && docker compose --env-file .env up -d)
done
```

Run during boot or later with:
```bash
/root/homelab-server/scripts/restart-services.sh
```

## Monitoring

### Basic Checks
```bash
# List all staging apps
ls -la /opt/apps/

# View running containers
docker ps --filter "label=com.raditya.homelab"

# Resource usage
docker stats /opt/apps/*/app --no-stream

# Logs
docker compose logs -f my-app-app
```

### Integration with Existing Scripts
- `/root/homelab-server/scripts/health-check.sh` already checks:
  - System health
  - Core services (CasaOS, Docker, Tailscale)
  - Hermes Adapter (18789)
  - 9router (20128)

Extend with custom checks:
```bash
# Example: check all staging apps
for app_dir in /opt/apps/*/; do
    app_name=$(basename "$app_dir")
    if docker compose -f "$app_dir/docker-compose.yml" exec -T my-app-app curl -sf http://127.0.0.1:3000/health; then
        echo "✅ $app_name healthy"
    else
        echo "❌ $app_name unhealthy"
    fi
done
```

## Case Studies

### Example: Deploy New Laravel App

1. **Prepare local app**:
```bash
# Local dev
cd ~/photo-review-laravel-vue
git checkout -b staging/my-new-app
# ... make changes ...
git commit -m "Staging: Add new feature"
git push origin staging/my-new-app
```

2. **Push Docker image**:
```bash
# Build in GitHub Actions (recommended)
# Or use local CI/CD
docker build -t ghcr.io/radityaputranto/my-new-app:staging .
docker push ghcr.io/radityaputranto/my-new-app:staging
```

3. **Deploy to staging**:
```bash
cp -r /opt/apps/template /opt/apps/my-new-app
cd /opt/apps/my-new-app

# Set app name and HTTPS port
sed -i 's/my-app/my-new-app/g' docker-compose.yml
sed -i 's/3000:3000/8082:8082/' docker-compose.yml

# Configure .env (copy from local .env and change DB name, etc.)
cp .env.example .env
nano .env  # Fill staging values

# Start
docker compose up -d

# Expose via Tailscale
tailscale serve --bg --https=443 http://127.0.0.1:8082

# Test
curl http://127.0.0.1:8082/health
```

### Example: Deploy Node.js API

1. **Use simple template**:
```bash
cp -r /opt/apps/template /opt/apps/api-service
cd /opt/apps/api-service

sed -i 's/my-app/api-service/g' docker-compose.yml
sed -i 's/3000:3000/3002:3002/' docker-compose.yml

cp .env.example .env
nano .env  # Set API_KEY, JWT_SECRET
```

2. **Expose via Tailscale**:
```bash
tailscale serve --bg --https=443 http://127.0.0.1:3002
```

## Troubleshooting

### Port Already in Use
```bash
# Find process using port
lsof -i :3002

# Either stop conflicting service or change compose port mapping
sed -i 's/3002:3002/3003:3002/' docker-compose.yml
docker compose up -d
```

### Container Crash Loop
```bash
cd /opt/apps/my-app
docker compose logs app
docker compose logs db

# Fix issue, then:
docker compose up -d
```

### Disk Space Issues
```bash
# Remove old logs and unused images
docker compose down
docker system prune -af --volumes

# Or specifically remove old staging images
docker image prune -af --filter "label=com.raditya.homelab.app="
```

## Best Practices

1. **Always bind to `127.0.0.1`**, expose via Tailscale/Cloudflare
2. **Use `.env.example`** for template, never commit `.env`
3. **Set `mem_limit`** based on expectations
4. **Include health checks** in compose files
5. **Mount volumes** only if you need data persistence
6. **Comment `restart: unless-stopped`** locally for debugging
7. **Test rollback path** before major updates

## Integration with Existing Stack

- **9router (20128)**: Available for staging apps via `9router` network
- **Hermes Agent**: Available via `hermes-serve (8642)` → `hermes-adapter (18789)` → Hermes3D proxy
- **Tailscale Serve**: Default HTTPS domain `radityaserver.tail33e23f.ts.net`
- **Cron**: Run scheduling logic in `/opt/apps/<app>/cron/` (if your app uses cron)

## Maintenance

### Weekly
- Check health of all staging apps (`health-check.sh`)
- Review logs for errors
- Update images with security patches (`docker compose pull`)

### Monthly
- Review and rotate secrets
- Check disk usage
- Clean up unused images/volumes

### Quarterly
- Backup staging app data (docker exports, DB dumps)
- Test rollback procedure
- Review resource allocation (`docker stats`)
