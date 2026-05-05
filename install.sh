#!/usr/bin/env bash
# Idempotent installer for zabbix-fail2ban.
# Author: Vasilii Zakharov <vasiliiazakharov@gmail.com>

set -euo pipefail

if ! id zabbix >/dev/null 2>&1; then
  echo "ERROR: user 'zabbix' not found." >&2
  exit 1
fi

CONF_DIR=/etc/zabbix/zabbix_agentd.d
SCRIPT_DIR=/usr/local/bin
SUDOERS_DIR=/etc/sudoers.d
SELF=$(cd "$(dirname "$0")" && pwd)

install -d -m 0755 "$CONF_DIR"
install -m 0644 "$SELF/userparameter_fail2ban.conf" -t "$CONF_DIR/"
install -m 0755 "$SELF/scripts/zbx_fail2ban.sh" -t "$SCRIPT_DIR/"

# Optional sudoers drop-in (only if directory exists).
if [[ -d "$SUDOERS_DIR" ]]; then
  install -m 0440 "$SELF/docs/sudoers.example" "$SUDOERS_DIR/zabbix-fail2ban"
  visudo -c -f "$SUDOERS_DIR/zabbix-fail2ban" >/dev/null
  echo "Installed sudoers rule: $SUDOERS_DIR/zabbix-fail2ban"
fi

if systemctl restart zabbix-agent2 2>/dev/null; then
  echo "Restarted zabbix-agent2"
elif systemctl restart zabbix-agent 2>/dev/null; then
  echo "Restarted zabbix-agent"
fi

echo "Installed."
