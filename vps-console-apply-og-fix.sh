#!/usr/bin/env bash
# Paste this entire file into the VPS web console / VNC as root.
# Applies the OG share-card fix without needing SSH from your Mac.
set -euo pipefail

APP_DIR="${APP_DIR:-/opt/nokhbegan}"
PATCH_URL="${PATCH_URL:-https://github.com/Ghazalara24/nokhbegan-og-tmp/releases/download/og-fix/nokhbegan-og-fix.tar.gz}"
HOME_IP="${HOME_IP:-202.133.89.35}"

echo "==> Unban Mac SSH IP (if fail2ban is active)"
if command -v fail2ban-client >/dev/null 2>&1; then
  fail2ban-client set sshd unbanip "$HOME_IP" 2>/dev/null || true
  fail2ban-client status sshd 2>/dev/null | head -40 || true
fi

echo "==> Download OG .next patch"
cd "$APP_DIR"
mkdir -p vps-bundle
curl -fL --retry 3 -o /tmp/nokhbegan-og-fix.tar.gz "$PATCH_URL"
tar -tzf /tmp/nokhbegan-og-fix.tar.gz | grep -q 'opengraph-image' || {
  echo "error: patch archive missing opengraph-image" >&2
  exit 1
}

echo "==> Replace vps-bundle/.next"
rm -rf vps-bundle/.next
tar -xzf /tmp/nokhbegan-og-fix.tar.gz -C vps-bundle
test -d "vps-bundle/.next/server/app/blog/[slug]/opengraph-image"

echo "==> Rebuild + recreate web container"
docker compose -f docker-compose.yml -f docker-compose.prebuilt.yml up -d --build --force-recreate web

echo "==> Wait for app"
sleep 8
docker compose -f docker-compose.yml -f docker-compose.prebuilt.yml ps

SLUG_URL="http://127.0.0.1:3002/blog/oil-minister-specialist-approach-bord"
echo "==> Verify OG on $SLUG_URL"
HTML="$(curl -fsS "$SLUG_URL")"
TITLE="$(printf '%s' "$HTML" | grep -oE 'property="og:title" content="[^"]*"' | head -1 || true)"
IMAGE="$(printf '%s' "$HTML" | grep -oE 'property="og:image" content="[^"]*"' | head -1 || true)"
echo "$TITLE"
echo "$IMAGE"

OG_CODE="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:3002/blog/oil-minister-specialist-approach-bord/opengraph-image" || true)"
echo "opengraph-image HTTP $OG_CODE"

if echo "$TITLE" | grep -q 'مجمع نخبگان ایران"' && ! echo "$TITLE" | grep -q 'بورد'; then
  echo "FAIL: og:title still site default" >&2
  exit 1
fi
if echo "$IMAGE" | grep -qE '/opengraph-image(\?|$)'; then
  echo "FAIL: og:image still root opengraph-image" >&2
  exit 1
fi
if [ "$OG_CODE" = "404" ]; then
  echo "FAIL: blog opengraph-image still 404" >&2
  exit 1
fi

echo "OK — OG fixed. Refresh Telegram share preview if cached."
