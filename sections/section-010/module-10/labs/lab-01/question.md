# Classify IPv4 Addresses

The network team of the `relay` station found nine IPv4 addresses in an old firewall configuration and wants to know what kind of address each one is. The list is in `addresses.txt` in your work folder `~/classify-155-010-01-01`, one address per line.

Write `classes.txt` in the same folder, with one line `<address>=<kind>` for every address in the list. Use these kinds: `private`, `loopback`, `link-local`, `documentation`, `shared`, `multicast`.

1. Label every private address.
2. Label the loopback address and the link-local address.
3. Label every documentation address.
4. Label the shared address and the multicast address.

You are done when `astrona submit --watch` shows every check passing. Do not change `addresses.txt`.
