#!/bin/sh
set -e

if [ -z "$NEXT_PUBLIC_MEDUSA_PUBLISHABLE_KEY" ]; then
  echo "Waiting for Medusa publishable API key in /shared/publishable.env..."
  i=0
  while [ ! -s /shared/publishable.env ] && [ "$i" -lt 90 ]; do
    sleep 2
    i=$((i + 1))
  done
  if [ -s /shared/publishable.env ]; then
    set -a
    . /shared/publishable.env
    set +a
  fi
fi

if [ -z "$NEXT_PUBLIC_MEDUSA_PUBLISHABLE_KEY" ]; then
  echo "ERROR: NEXT_PUBLIC_MEDUSA_PUBLISHABLE_KEY is still empty."
  exit 1
fi

cd /server/apps/storefront
STOREFRONT_MODE="${STOREFRONT_MODE:-dev}"
if [ "$STOREFRONT_MODE" = "production" ]; then
  BACKEND_HEALTH_URL="${MEDUSA_BACKEND_URL:-http://127.0.0.1:9000}/health"
  echo "Waiting for Medusa backend at ${BACKEND_HEALTH_URL}..."
  i=0
  while [ "$i" -lt 30 ]; do
    if wget -q -T 2 -O /dev/null "$BACKEND_HEALTH_URL" 2>/dev/null; then
      break
    fi
    sleep 2
    i=$((i + 1))
  done
  export NODE_ENV=production
  export NEXT_TELEMETRY_DISABLED=1
  echo "Building Medusa Next.js Storefront (production, webpack)..."
  pnpm exec next build --webpack
  echo "Starting Medusa Next.js Storefront (production) on 0.0.0.0:8000..."
  exec pnpm exec next start -p 8000 -H 0.0.0.0
fi
echo "Starting Medusa Next.js Storefront on 0.0.0.0:8000..."
exec pnpm exec next dev -p 8000 -H 0.0.0.0
