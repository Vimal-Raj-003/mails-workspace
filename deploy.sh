#!/usr/bin/env bash
set -euo pipefail

# VIMS Enterprise Workspace — One-Command Deploy & App Configuration Script
# Runs Nextcloud + SnappyMail + Calendar + Contacts + Tasks + Notes + Talk + Meeting link

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [ ! -f .env ]; then
  echo "Generating .env with random secure passwords..."
  cp .env.example .env
  RAND_ROOT="$(openssl rand -hex 16)"
  RAND_DB="$(openssl rand -hex 16)"
  RAND_ADMIN="$(openssl rand -base64 14 | tr -dc 'A-Za-z0-9' | head -c 16)"
  sed -i "s|change_me_strong_root_pass|${RAND_ROOT}|g" .env
  sed -i "s|change_me_strong_db_pass|${RAND_DB}|g" .env
  sed -i "s|change_me_strong_admin_pass|${RAND_ADMIN}|g" .env
  echo "Created .env (admin user: vimal)."
fi

# Ensure Docker is running
if ! docker info >/dev/null 2>&1; then
  echo "Starting Docker daemon..."
  sudo service docker start || sudo systemctl start docker || true
  sleep 3
fi

mkdir -p data/db data/nextcloud

echo "Starting Nextcloud + MariaDB + Redis containers..."
docker compose up -d

echo "Waiting for Nextcloud initialization..."
for i in $(seq 1 60); do
  if docker exec -u www-data vims-workspace-app php occ status 2>/dev/null | grep -q "installed: true"; then
    echo "Nextcloud is initialized!"
    break
  fi
  sleep 5
done

echo "Configuring reverse-proxy & trusted domains..."
docker exec -u www-data vims-workspace-app php occ config:system:set overwriteprotocol --value="https"
docker exec -u www-data vims-workspace-app php occ config:system:set trusted_proxies 0 --value="127.0.0.1"
docker exec -u www-data vims-workspace-app php occ config:system:set trusted_proxies 1 --value="10.0.0.0/8"
docker exec -u www-data vims-workspace-app php occ config:system:set trusted_proxies 2 --value="172.16.0.0/12"
docker exec -u www-data vims-workspace-app php occ config:system:set default_phone_region --value="IN"

if [ -n "${PUBLIC_HOST:-}" ]; then
  docker exec -u www-data vims-workspace-app php occ config:system:set trusted_domains 2 --value="${PUBLIC_HOST}"
  docker exec -u www-data vims-workspace-app php occ config:system:set overwritehost --value="${PUBLIC_HOST}"
fi

echo "Installing lightweight Zoho Workplace equivalent apps..."
APPS=(snappymail calendar contacts tasks notes spreed external)
for app in "${APPS[@]}"; do
  echo " -> Installing/enabling $app..."
  docker exec -u www-data vims-workspace-app php occ app:install "$app" 2>/dev/null || \
  docker exec -u www-data vims-workspace-app php occ app:enable "$app" 2>/dev/null || true
done

echo "Adding Meeting (Jitsi Meet) shortcut to top navigation bar..."
docker exec -u www-data vims-workspace-app php occ config:app:set external sites --value='{"1":{"id":1,"name":"Meeting","url":"https://meet.jit.si/vimsenterprise-meeting","lang":"","type":"link","device":"","icon":"external.svg","groups":[],"redirect":false}}' --type=string || true

echo "Deployment complete!"
docker compose ps
