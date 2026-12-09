#!/bin/bash
# Backup critical config files

DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/root/homelab-backups/$DATE"
mkdir -p "$BACKUP_DIR"

echo "Backing up to $BACKUP_DIR"

# System configs
cp /etc/cron.d/auto-shutdown "$BACKUP_DIR/" 2>/dev/null
cp /etc/systemd/system/9router.service "$BACKUP_DIR/" 2>/dev/null
cp /etc/systemd/system/hermes-serve.service "$BACKUP_DIR/" 2>/dev/null
cp /etc/timezone "$BACKUP_DIR/" 2>/dev/null
cp /etc/localtime "$BACKUP_DIR/" 2>/dev/null

# Hermes configs
cp -r /root/.hermes "$BACKUP_DIR/dot-hermes" 2>/dev/null

# CasaOS app configs
cp -r /var/lib/casaos/apps/big-bear-n8n "$BACKUP_DIR/casaos-n8n" 2>/dev/null
cp -r /var/lib/casaos/apps/gallant_thiago "$BACKUP_DIR/casaos-web" 2>/dev/null

# Hermes3D configs
cp /opt/data/hermes3d/docker-compose.yml "$BACKUP_DIR/" 2>/dev/null
cp /opt/data/hermes3d/Dockerfile.local "$BACKUP_DIR/" 2>/dev/null
cp /opt/data/hermes3d/.env "$BACKUP_DIR/" 2>/dev/null
cp -r /opt/data/hermes3d/data/studio "$BACKUP_DIR/hermes3d-studio" 2>/dev/null

# Photo review
cp /home/raditya/photo-review-laravel-vue/docker-compose.prod.yml "$BACKUP_DIR/" 2>/dev/null

echo "Backup complete: $BACKUP_DIR"
ls -la "$BACKUP_DIR"
