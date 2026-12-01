#!/usr/bin/env bash
# Read-only check: Management EC2 / MySQL / CloudStack services.
set -uo pipefail
echo "Host: $(hostname)"
date -u
. /etc/os-release && echo "OS: $PRETTY_NAME"
for svc in mysql cloudstack-management; do
  printf '%s: ' "$svc"
  systemctl is-active "$svc" || true
done
echo "=== Listening ports ==="
sudo ss -lntp | grep -E ':(3306|8080|8250)\b' || true
echo "=== Local CloudStack UI ==="
curl -sS -o /dev/null -w 'HTTP %{http_code} (%{time_total}s)\n' --max-time 15 http://127.0.0.1:8080/client/ || true
echo "=== Package versions ==="
dpkg-query -W -f='${binary:Package} ${Version}\n' mysql-server cloudstack-management 2>/dev/null || true
echo "Do not rerun cloudstack-setup-databases or change DB keys on an existing system."
