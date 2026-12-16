#!/usr/bin/env bash
# Paste into VPS web console / VNC as root.
# 1) Repair SSH (banner / fail2ban / restart sshd)
# 2) Unban operator IPs
# 3) Apply editorial+SEO SQL cleanup
set -euo pipefail

APP_DIR="${APP_DIR:-/opt/nokhbegan}"
HOME_IP="${HOME_IP:-202.133.89.35}"
SQL_URL="${SQL_URL:-https://raw.githubusercontent.com/Ghazalara24/nokhbegan-og-tmp/main/editorial-cleanup-live.sql}"

echo "==> $(date -Is) host=$(hostname) whoami=$(whoami)"

echo "==> Diagnose SSH listeners"
ss -lntp 2>/dev/null | grep -E ':22|:2222' || netstat -lntp 2>/dev/null | grep -E ':22|:2222' || true
systemctl is-active ssh || systemctl is-active sshd || true
systemctl status ssh --no-pager -l 2>/dev/null | head -40 || systemctl status sshd --no-pager -l 2>/dev/null | head -40 || true

echo "==> Unban common operator IPs (fail2ban)"
if command -v fail2ban-client >/dev/null 2>&1; then
  for ip in "$HOME_IP" 202.133.89.35; do
    fail2ban-client set sshd unbanip "$ip" 2>/dev/null || true
    fail2ban-client set sshd unbanip "$ip" 2>/dev/null || true
  done
  # Flush sshd jail if present
  fail2ban-client unban --all 2>/dev/null || true
  fail2ban-client status sshd 2>/dev/null | head -50 || true
fi

echo "==> Soft-open SSH in firewall"
if command -v ufw >/dev/null 2>&1; then
  ufw allow OpenSSH 2>/dev/null || ufw allow 22/tcp 2>/dev/null || true
  ufw status numbered 2>/dev/null | head -30 || true
fi
iptables -D INPUT -p tcp --dport 22 -j DROP 2>/dev/null || true
iptables -I INPUT -p tcp --dport 22 -j ACCEPT 2>/dev/null || true

echo "==> Restart SSH daemon"
systemctl restart ssh 2>/dev/null || systemctl restart sshd 2>/dev/null || service ssh restart 2>/dev/null || service sshd restart 2>/dev/null || true
sleep 2
# Ensure sshd is actually running
if ! pgrep -x sshd >/dev/null 2>&1 && ! pgrep -x ssh >/dev/null 2>&1; then
  echo "WARN: sshd process not found — trying /usr/sbin/sshd"
  /usr/sbin/sshd || true
fi
ss -lntp 2>/dev/null | grep -E ':22' || true
# Local banner self-test
timeout 3 bash -c 'exec 3<>/dev/tcp/127.0.0.1/22; head -c 40 <&3; echo' 2>/dev/null || \
  timeout 3 nc -w 2 127.0.0.1 22 | head -c 40 || echo "local banner probe failed"

echo "==> Download + apply editorial SQL"
curl -fsSL --retry 3 -o /tmp/editorial-cleanup-live.sql "$SQL_URL"
grep -q "kazakhstan-physical-ai-pioneer" /tmp/editorial-cleanup-live.sql
cd "$APP_DIR"
if docker compose ps --services 2>/dev/null | grep -qx db; then
  docker compose exec -T db psql -U nokhbegan -d nokhbegan < /tmp/editorial-cleanup-live.sql
else
  echo "ERROR: docker compose db service not found in $APP_DIR" >&2
  docker ps || true
  exit 1
fi

echo "==> Restart web container to bust caches"
if docker compose ps --status running --services 2>/dev/null | grep -qx web; then
  docker compose restart web || true
  sleep 5
fi

echo "==> Verify"
curl -sS -o /dev/null -w "blog:%{http_code}\n" http://127.0.0.1:3002/blog || true
curl -sS http://127.0.0.1:3002/blog 2>/dev/null | grep -c 'msg-1405-' || echo "msg:0"
curl -sS http://127.0.0.1:3002/blog 2>/dev/null | grep -c 'asia-iq-ranking' || echo "asia:0"
curl -sS -o /dev/null -w "ssh_local_banner_http_site:%{http_code}\n" http://127.0.0.1:3002/ || true

echo "OK — SSH repair attempted + editorial cleanup applied."
echo "From your Mac, test: ssh root@$(hostname -I 2>/dev/null | awk '{print $1}')"
