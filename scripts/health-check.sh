#!/bin/bash
# Health check script for homelab server

echo "=== Homelab Health Check ==="
echo "Date: $(date)"
echo "Host: $(hostname)"
echo ""

echo "--- System ---"
uptime
free -h
df -h /
echo ""

echo "--- Services ---"
for svc in docker tailscaled 9router hermes-serve casaos cron sshd; do
    status=$(systemctl is-active "$svc" 2>/dev/null || echo "not found")
    printf "%-25s %s\n" "$svc:" "$status"
done
echo ""

echo "--- Docker Containers ---"
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
echo ""

echo "--- Ports ---"
ss -tulpn | grep -E ':22|:80|:139|:445|:5678|:8080|:8081|:18789|:20128|:3000|:41641'
echo ""

echo "--- Tailscale ---"
tailscale status --peers=false 2>/dev/null || echo "Not connected"
echo ""

echo "--- Hermes Adapter ---"
curl -s http://127.0.0.1:18789 2>/dev/null | head -1 || echo "Not responding"
echo ""

echo "--- 9router ---"
curl -s http://127.0.0.1:20128/v1/models 2>/dev/null | head -1 || echo "Not responding"
echo ""

echo "=== Done ==="
