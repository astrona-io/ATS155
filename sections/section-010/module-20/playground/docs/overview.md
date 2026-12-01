# Guided Practice: Subnets And CIDR

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages, to work out subnets with `ipcalc`, and to put addresses on a practice interface.

## Starting state

The virtual machine runs Ubuntu 24.04 with iproute2 6.1.0 and `ipcalc` 0.51. You are logged in as the user `student`, who can use `sudo`. Besides the loopback interface and the network card, the machine has a practice interface `lab1`. It is switched on, has no IPv4 address and is joined to no network.

## Suggested exercises

1. Show the network part and host part of `192.168.155.70/26` with `ipcalc 192.168.155.70/26`.
2. Convert the netmask `255.255.255.240` to a prefix length with `ipcalc -b 10.20.30.40/255.255.255.240`.
3. Find the network, broadcast address and host range of `172.16.40.200/20`, first by hand, then with `ipcalc -b`.
4. Split `192.168.155.0/24` into four subnets with `ipcalc -b 192.168.155.0/24 /26`, then into eight.
5. Add `192.168.155.129/26` to `lab1` with `sudo ip addr add`, read `ip route`, and compare `ip route get 192.168.155.140` with `ip route get 192.168.155.200`.
6. Undo the change with `sudo ip addr del 192.168.155.129/26 dev lab1`.

Only exercises 5 and 6 change the machine, and only until the next reboot.
