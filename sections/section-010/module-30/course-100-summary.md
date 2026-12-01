# Summary

The kernel sends every packet by its routing table, which `ip route` prints. Routes without `via` lead to local subnets, and the host reaches them directly. The default route, `default via <gateway> dev <interface>`, matches every other address and sends it to the default gateway, a router on a local subnet. When several routes match, the one with the longest prefix wins; between routes with the same prefix, the lower metric wins. `ip route get <address>` shows the route the kernel picks.

Without a default route, every address outside the local subnets fails with `Network is unreachable`. `sudo ip route add default via <gateway> dev <interface>` repairs it, and `sudo ip route del` with the same words removes a route. The gateway must be on a local subnet.

IPv6 addresses have 128 bits, written as eight groups of four hexadecimal digits. Leading zeros may be dropped, and one run of zero groups may be written as `::`. Most IPv6 subnets are `/64`. Every host has the loopback address `::1` and a link-local `fe80::` address on each interface. `ping ::1` tests IPv6 on the loopback interface; it fails when `net.ipv6.conf.lo.disable_ipv6` is `1`.

Key facts to remember:

- `default` = `0.0.0.0/0`; the gateway must be reachable directly.
- Longest prefix first, then the lowest metric.
- `::1/128` loopback, `fe80::/10` link-local, `fd00::/8` unique local, `2001:db8::/32` documentation, `2000::/3` global.
- `sudo sysctl -w net.ipv6.conf.lo.disable_ipv6=0` switches IPv6 back on for loopback.

<!-- astrona:playground:destroy -->
