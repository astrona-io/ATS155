# Guided Practice: IPv4 Addresses

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages and to try `ipcalc` on any address you like.

## Starting state

The virtual machine runs Ubuntu 24.04 with iproute2 6.1.0 and `ipcalc` 0.51. You are logged in as the user `student`, who can use `sudo`. Besides the loopback interface and the network card, the machine has a practice interface `lab0` with the address `192.168.155.10/24`. It is joined to no network.

## Suggested exercises

1. List the IPv4 addresses of the machine with `ip -4 -br addr`.
2. Show the address of `lab0` in binary with `ipcalc 192.168.155.10/24`, and convert the octet `155` to binary by hand to check it.
3. Run `ipcalc -b 172.31.200.9/12` and `ipcalc -b 172.32.0.9/12` and compare the last lines.
4. Check a loopback, a link-local and a multicast address with `ipcalc -b`, such as `127.0.0.1/8`, `169.254.10.20/16` and `224.0.0.251/4`.
5. Run `ipcalc -b 192.0.2.10/24` and notice that `ipcalc` does not mark the documentation range.

Every command in this playground only reads; none of them changes the machine.
