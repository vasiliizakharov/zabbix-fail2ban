#!/usr/bin/env bash
# fail2ban metrics for Zabbix.
# Author: Vasilii Zakharov <vasiliiazakharov@gmail.com>
#
# Tries plain fail2ban-client first, then sudo. Configure sudoers if you want
# to avoid the fork.

set -euo pipefail

f2b() {
  if fail2ban-client "$@" 2>/dev/null; then
    return
  fi
  sudo -n fail2ban-client "$@" 2>/dev/null
}

list_jails() {
  f2b status \
    | awk -F: '/Jail list/{print $2}' \
    | tr -d ' ' \
    | tr ',' '\n'
}

mode="${1:-}"
jail="${2:-}"

discovery() {
  local first=1
  printf '{"data":['
  while IFS= read -r j; do
    [[ -z "$j" ]] && continue
    if [[ $first -eq 1 ]]; then first=0; else printf ','; fi
    printf '{"{#JAIL}":"%s"}' "$j"
  done < <(list_jails)
  printf ']}\n'
}

jails_count() {
  list_jails | grep -c .
}

jail_field() {
  local j="$1" field="$2"
  f2b status "$j" 2>/dev/null \
    | awk -F': ' -v f="$field" 'index($1,f){gsub(/^[ \t]+/,"",$2); print $2; exit}'
}

banned() {
  local v
  v=$(jail_field "$jail" "Currently banned")
  echo "${v:-0}"
}

failed() {
  local v
  v=$(jail_field "$jail" "Total failed")
  echo "${v:-0}"
}

banned_total() {
  local v
  v=$(jail_field "$jail" "Total banned")
  echo "${v:-0}"
}

global_banned() {
  local sum=0 v
  while IFS= read -r j; do
    [[ -z "$j" ]] && continue
    v=$(jail_field "$j" "Currently banned")
    sum=$((sum + ${v:-0}))
  done < <(list_jails)
  echo "$sum"
}

case "$mode" in
  discovery)    discovery ;;
  jails_count)  jails_count ;;
  banned)       banned ;;
  failed)       failed ;;
  banned_total) banned_total ;;
  global_banned) global_banned ;;
  *) echo "usage: $0 {discovery|jails_count|banned JAIL|failed JAIL|banned_total JAIL|global_banned}" >&2; exit 2 ;;
esac
