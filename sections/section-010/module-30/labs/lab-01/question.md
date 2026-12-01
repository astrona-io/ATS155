# Repair A Host's Network Settings

The host `beacon` can reach its local subnet but nothing beyond it, and a health check that connects to `::1` fails. The network team wrote the address of the default gateway in `network.txt` in your work folder `~/repair-155-010-03-01`.

1. Give the host a default route through that gateway, on the interface that reaches it.
2. Make `ping -c 1 ::1` work again.
3. Write `report.txt` in the same folder with one line `linklocal=<address>`: the link-local IPv6 address of the interface that reaches the gateway.

You are done when `astrona submit --watch` shows every check passing. Do not change `network.txt`.
