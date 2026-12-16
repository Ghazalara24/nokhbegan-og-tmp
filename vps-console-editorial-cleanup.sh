#!/usr/bin/env bash
# Apply editorial cleanup on the VPS (DB SQL + fail2ban unban for Mac SSH).
# Invoked remotely via GitHub Actions or pasted into the VPS console.
set -euo pipefail

APP_DIR="${APP_DIR:-/opt/nokhbegan}"
HOME_IP="${HOME_IP:-202.133.89.35}"
SQL_URL="${SQL_URL:-https://raw.githubusercontent.com/Ghazalara24/nokhbegan-og-tmp/main/editorial-cleanup-live.sql}"

echo "==> Unban Mac SSH IP (if fail2ban is active)"
if command -v fail2ban-client >/dev/null 2>&1; then
  fail2ban-client set sshd unbanip "$HOME_IP" 2>/dev/null || true
  fail2ban-client status sshd 2>/dev/null | head -40 || true
fi

# Also try ufw / iptables soft reopen if sshd is bound but filtered
if command -v ufw >/dev/null 2>&1; then
  ufw status 2>/dev/null | head -20 || true
fi

echo "==> Download cleanup SQL"
curl -fsSL --retry 3 -o /tmp/editorial-cleanup-live.sql "$SQL_URL"
grep -q "kazakhstan-physical-ai-pioneer" /tmp/editorial-cleanup-live.sql

echo "==> Apply SQL inside Postgres"
cd "$APP_DIR"
docker compose exec -T db psql -U nokhbegan -d nokhbegan < /tmp/editorial-cleanup-live.sql

echo "==> Restart web to clear caches (if running)"
if docker compose ps --status running --services 2>/dev/null | grep -qx web; then
  docker compose restart web || true
  sleep 6
fi

echo "==> Verify locally"
curl -sS -o /dev/null -w "blog:%{http_code}\n" http://127.0.0.1:3002/blog || true
curl -sS -o /dev/null -w "kz:%{http_code}\n" http://127.0.0.1:3002/blog/kazakhstan-physical-ai-pioneer || true
curl -sS -o /dev/null -w "asia-iq:%{http_code}\n" http://127.0.0.1:3002/n/asia-iq-ranking-2026 || true
curl -sS http://127.0.0.1:3002/blog 2>/dev/null | grep -c 'msg-1405-' || echo "msg-count:0"
curl -sS http://127.0.0.1:3002/blog 2>/dev/null | grep -c 'asia-iq-ranking' || echo "asia-iq-count:0"

echo "OK — editorial cleanup applied."
