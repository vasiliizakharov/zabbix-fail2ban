# Triggers

| Name | Severity | Condition |
|------|----------|-----------|
| {#JAIL}: ban spike | Warning | `change(banned.total[{#JAIL}]) > {$ZBX.F2B.BAN.SPIKE}` |

A "ban spike" is a useful early-warning signal for credential stuffing,
SSH bruteforce campaigns, or web app fuzzing. Tune
`{$ZBX.F2B.BAN.SPIKE}` per environment — quiet hosts can use a lower
value (5–10), busy WAFs need higher (50+).

## Optional

If you also want to alert on jail downtime (jail listed in discovery but
`banned[{#JAIL}]` returns ZBX_NOTSUPPORTED), add a trigger prototype on
`nodata` of the `banned` item.
