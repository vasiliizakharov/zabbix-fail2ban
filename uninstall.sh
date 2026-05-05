#!/usr/bin/env bash
set -euo pipefail
rm -f /etc/zabbix/zabbix_agentd.d/userparameter_fail2ban.conf
rm -f /usr/local/bin/zbx_fail2ban.sh
rm -f /etc/sudoers.d/zabbix-fail2ban
systemctl restart zabbix-agent2 2>/dev/null || systemctl restart zabbix-agent 2>/dev/null || true
echo "Uninstalled."
