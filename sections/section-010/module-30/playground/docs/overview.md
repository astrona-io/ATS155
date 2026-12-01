# Guided Practice: Gateways And IPv6

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages, to read the routing table and to try IPv6 addresses.

## Starting state

The virtual machine runs Ubuntu 24.04 with iproute2 6.1.0. You are logged in as the user `student`, who can use `sudo`. Besides the loopback interface and the network card, the machine has a practice interface `lab0` with the address `192.168.155.10/24`. It is joined to no network.

## Suggested exercises

1. Print the routing table with `ip route` and name the default gateway and its interface.
2. Compare `ip route get 192.0.2.10`, `ip route get 10.0.2.40` and `ip route get 192.168.155.20`.
3. Add a second default route with `sudo ip route add default via 192.168.155.1 dev lab0 metric 500`, check which one `ip route get` uses, then remove it with `sudo ip route del default via 192.168.155.1 dev lab0 metric 500`.
4. List the IPv6 addresses with `ip -6 -br addr` and name the kind of each one.
5. Test the IPv6 loopback address with `ping -c 1 ::1`.
6. Add `2001:db8:155::10/64` to `lab0`, read `ip -6 route`, then remove the address with `sudo ip -6 addr del 2001:db8:155::10/64 dev lab0`.

Exercises 3 and 6 change the machine until the next reboot; each one ends with its undo command.
