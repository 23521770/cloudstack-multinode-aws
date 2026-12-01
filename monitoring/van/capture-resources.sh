#!/usr/bin/env bash
# CPU/RAM/disk/process snapshot; read-only.
set -euo pipefail
ROLE="${1:-management}"
case "$ROLE" in management|compute) ;; *) echo "Usage: bash $0 management|compute" >&2; exit 2;; esac
echo "HOST=$(hostname) ROLE=$ROLE TIME_UTC=$(date -u +%FT%TZ)"
echo "=== CPU ==="
uptime
top -b -n 1 | head -n 15
echo "=== RAM ==="
free -h
echo "=== Storage ==="
df -hT
echo "=== CloudStack / KVM process utilization ==="
if [[ "$ROLE" == "management" ]]; then
  ps -eo pid,comm,%cpu,%mem,rss,args --sort=-%cpu | grep -E '(^ *PID|[j]ava|[c]loudstack)' | head -n 20 || true
else
  ps -eo pid,comm,%cpu,%mem,rss,args --sort=-%cpu | grep -E '(^ *PID|[q]emu-system|[q]emu-kvm|[l]ibvirtd)' | head -n 20 || true
  command -v virsh >/dev/null && sudo virsh list --all || true
fi
echo "For screenshots: htop, filter java (Management) or qemu (Compute)."
echo "These are point-in-time observations, not a long-term benchmark."
