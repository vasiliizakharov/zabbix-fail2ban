# zabbix-fail2ban

Zabbix 7.0 template for fail2ban: discovers jails dynamically and tracks
per-jail counters plus a global "currently banned" gauge.

## What it monitors

- LLD discovery of all configured jails
- Per jail: currently banned, total banned, total failed
- Global: jails count, sum of currently-banned across jails

## Requirements

- Zabbix agent 5.0+
- fail2ban 0.10+
- `fail2ban-client` callable by the zabbix user (sudoers drop-in shipped)

## Install

```sh
sudo ./install.sh
```

The installer drops a sudoers rule at `/etc/sudoers.d/zabbix-fail2ban` (it
runs `visudo -c` to validate). Then import `template/template.yaml` in the
Zabbix UI.

## Items

- `fail2ban.jails.discovery` (LLD)
- `fail2ban.jails.count`, `fail2ban.global.banned`
- `fail2ban.jail.banned[name]`
- `fail2ban.jail.failed[name]`
- `fail2ban.jail.banned.total[name]`

## Triggers

See [docs/triggers.md](docs/triggers.md).

## Macros

| Macro | Default |
|-------|---------|
| `{$ZBX.F2B.BAN.SPIKE}` | 20 (bans per 5m) |

## Troubleshooting

- `ZBX_NOTSUPPORTED` on `fail2ban.jails.discovery`: confirm the agent runs
  as `zabbix` and that `sudo -n fail2ban-client status` works:

  ```sh
  sudo -u zabbix sudo -n fail2ban-client status
  ```

- Empty banned counts after a fail2ban restart: the in-memory counters
  reset on `fail2ban-client reload`. Database persistence depends on
  `dbfile` config.

## License

MIT — see [LICENSE](LICENSE).
