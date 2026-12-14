#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/var/www/html"
cd "$APP_DIR"

echo "Starting TechHire PHP-FPM container..."

# Require APP_KEY in production (never auto-generate or overwrite existing key)
if [ -z "${APP_KEY:-}" ]; then
  if [ -f "$APP_DIR/.env" ] && grep -qE '^APP_KEY=base64:.+' "$APP_DIR/.env"; then
    :
  else
    echo "ERROR: APP_KEY is not set. Provide APP_KEY in .env.production before starting." >&2
    exit 1
  fi
fi

# Ensure required writable directories exist with proper ownership
mkdir -p \
  "$APP_DIR/storage/app/private" \
  "$APP_DIR/storage/app/public" \
  "$APP_DIR/storage/framework/cache/data" \
  "$APP_DIR/storage/framework/sessions" \
  "$APP_DIR/storage/framework/views" \
  "$APP_DIR/storage/logs" \
  "$APP_DIR/bootstrap/cache"

chown -R www-data:www-data "$APP_DIR/storage" "$APP_DIR/bootstrap/cache"
chmod -R 775 "$APP_DIR/storage" "$APP_DIR/bootstrap/cache"

# Wait for MariaDB service
DB_HOST="${DB_HOST:-db}"
DB_PORT="${DB_PORT:-3306}"
RETRIES=30

echo "Waiting for database at ${DB_HOST}:${DB_PORT}..."
until nc -z "$DB_HOST" "$DB_PORT"; do
  RETRIES=$((RETRIES - 1))
  if [ "$RETRIES" -le 0 ]; then
    echo "ERROR: Timed out waiting for database at ${DB_HOST}:${DB_PORT}." >&2
    exit 1
  fi
  sleep 2
done
echo "Database is reachable."

# Create public/storage symlink if missing
if [ ! -L "$APP_DIR/public/storage" ] && [ ! -e "$APP_DIR/public/storage" ]; then
  php artisan storage:link
fi

# Cache Laravel and Filament configuration when running in production
if [ "${APP_ENV:-production}" = "production" ]; then
  echo "Warming Laravel and Filament caches..."
  php artisan optimize
  php artisan filament:optimize
  chown -R www-data:www-data "$APP_DIR/storage" "$APP_DIR/bootstrap/cache"
fi

# Start cron for Laravel scheduler if installed
if command -v service >/dev/null 2>&1 && [ -f /etc/cron.d/laravel-scheduler ]; then
  service cron start
fi

echo "TechHire PHP-FPM container ready."
exec "$@"
