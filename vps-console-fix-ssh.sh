#!/usr/bin/env bash
# Paste into VPS web console / VNC as root.
# Restores SSH (banner/sshd/fail2ban), then applies editorial SEO SQL.
set -euo pipefail

HOME_IP="${HOME_IP:-202.133.89.35}"
APP_DIR="${APP_DIR:-/opt/nokhbegan}"
SQL_URL="${SQL_URL:-https://raw.githubusercontent.com/Ghazalara24/nokhbegan-og-tmp/main/editorial-cleanup-live.sql}"

echo "==> $(date -Is) fix SSH on $(hostname)"

echo "==> Unban / allow Mac IP"
if command -v fail2ban-client >/dev/null 2>&1; then
  fail2ban-client set sshd unbanip "$HOME_IP" 2>/dev/null || true
  fail2ban-client set sshd unbanip 127.0.0.1 2>/dev/null || true
  fail2ban-client reload 2>/dev/null || true
  fail2ban-client status sshd 2>/dev/null | head -50 || true
fi
if command -v ufw >/dev/null 2>&1; then
  ufw allow OpenSSH 2>/dev/null || ufw allow 22/tcp 2>/dev/null || true
  ufw status 2>/dev/null | head -20 || true
fi
iptables -D INPUT -s "$HOME_IP" -j DROP 2>/dev/null || true
iptables -I INPUT -s "$HOME_IP" -p tcp --dport 22 -j ACCEPT 2>/dev/null || true

echo "==> Restart sshd"
systemctl restart ssh 2>/dev/null || systemctl restart sshd 2>/dev/null || service ssh restart 2>/dev/null || service sshd restart 2>/dev/null || true
sleep 2
systemctl status ssh --no-pager -l 2>/dev/null | head -25 || systemctl status sshd --no-pager -l 2>/dev/null | head -25 || true
ss -lntp | grep -E ':22|:2222' || netstat -lntp 2>/dev/null | grep -E ':22|:2222' || true

# Prove banner locally
timeout 3 bash -c 'exec 3<>/dev/tcp/127.0.0.1/22; head -c 40 <&3; echo' 2>/dev/null || \
  timeout 3 bash -c 'exec 3<>/dev/tcp/0.0.0.0/22; head -c 40 <&3; echo' 2>/dev/null || \
  echo "WARN: local banner probe failed"

echo "==> Apply editorial SQL (if app present)"
if [[ -d "$APP_DIR" ]]; then
  cd "$APP_DIR"
  curl -fsSL --retry 3 -o /tmp/editorial-cleanup-live.sql "$SQL_URL"
  if docker compose ps --status running --services 2>/dev/null | grep -qx db; then
    docker compose exec -T db psql -U nokhbegan -d nokhbegan < /tmp/editorial-cleanup-live.sql
  else
    echo "WARN: db container not running"
  fi
  if docker compose ps --status running --services 2>/dev/null | grep -qx web; then
    docker compose restart web || true
  fi
fi

echo "==> Health"
curl -sS -o /dev/null -w "local3002:%{http_code}\n" http://127.0.0.1:3002/api/health || true
echo "OK — SSH restart attempted. From Mac: ssh root@171.22.26.172"
