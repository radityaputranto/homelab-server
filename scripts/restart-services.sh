#!/bin/bash
# Restart all services in correct order
# Auto-detects apps in /opt/apps/

set -e

echo "=== Restarting Homelab Services ==="
echo "Date: $(date)"
echo ""

# 1. Core services
echo "1. Core services..."
systemctl restart docker
sleep 5

# 2. AI Gateway
echo "2. 9router..."
systemctl restart 9router
sleep 3

# 3. Hermes API
echo "3. Hermes API..."
systemctl restart hermes-serve
sleep 3

# 4. Hermes Adapter (needs Hermes API)
echo "4. Hermes Adapter..."
cd /opt/data/hermes3d
HERMES_API_URL=http://127.0.0.1:8642 \
HERMES_API_KEY=$(grep api_server_key /root/.hermes/config.yaml | awk '{print $2}') \
HERMES_ADAPTER_PORT=18789 \
HERMES_MODEL=hermes-combo \
nohup npm run hermes-adapter > /opt/data/hermes3d-logs/hermes-adapter.log 2>&1 &
sleep 3

# 5. Hermes3D Container
echo "5. Hermes3D..."
docker compose -f /opt/data/hermes3d/docker-compose.yml up -d --force-recreate
sleep 5

# 6. Tailscale Serve
echo "6. Tailscale HTTPS..."
tailscale serve --yes --bg --https=443 http://127.0.0.1:3000

# 7. n8n stack (CasaOS)
echo "7. n8n (CasaOS)..."
docker compose -f /var/lib/casaos/apps/big-bear-n8n/docker-compose.yml up -d --force-recreate

# 8. Web Raditya (CasaOS)
echo "8. Web Raditya (CasaOS)..."
docker compose -f /var/lib/casaos/apps/gallant_thiago/docker-compose.yml up -d --force-recreate

# 9. Photo Review
echo "9. Photo Review..."
docker compose -f /home/raditya/photo-review-laravel-vue/docker-compose.prod.yml up -d --force-recreate

# 10. Staging Apps in /opt/apps/
echo "10. Staging apps..."
if [ -d "/opt/apps" ]; then
    for app_dir in /opt/apps/*/; do
        [ -d "$app_dir" ] || continue
        app_name=$(basename "$app_dir")
        
        # Skip template and non-app directories
        [ "$app_name" = "template" ] && continue
        [ -f "$app_dir/docker-compose.yml" ] || continue
        
        echo "   Starting $app_name..."
        (cd "$app_dir" && docker compose up -d --force-recreate)
        sleep 2
    done
fi

echo ""
echo "=== All services restarted ==="
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
