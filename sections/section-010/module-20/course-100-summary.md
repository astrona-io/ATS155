# Summary

The prefix length splits an IPv4 address into a network part and a host part. The network part is the same for every host on a subnet; the host part names one host. A netmask writes the same split as an address, with a 1 for every network bit and a 0 for every host bit: `/24` is `255.255.255.0` and `/26` is `255.255.255.192`. Two addresses are on the same subnet only when their network parts are equal.

Every subnet has a network address, with all host bits 0, and a broadcast address, with all host bits 1. Neither may be given to a host. The usable hosts lie between them, and their number is 2^(32 − prefix) − 2. A `/31` is a point-to-point link with two hosts, and a `/32` names one single host. `ipcalc` prints all of these values, and it accepts a netmask in place of a prefix.

Splitting a network adds network bits: each extra bit doubles the number of subnets and halves their size. `ipcalc <network> /<new prefix>` lists the new subnets. `sudo ip addr add <address>/<prefix> dev <interface>` puts an address on an interface, and the kernel adds a route for its subnet. `sudo ip addr del` with the same address and prefix undoes it.

Key facts to remember:

- `/24` = `255.255.255.0`, 254 hosts. `/26` = `255.255.255.192`, 62 hosts. `/28` = `255.255.255.240`, 14 hosts.
- Network address: host bits all 0. Broadcast address: host bits all 1.
- Usable hosts = 2^(32 − prefix) − 2, except for `/31` and `/32`.
- Always add an address with its prefix; without it, `ip` uses `/32`.

<!-- astrona:playground:destroy -->
