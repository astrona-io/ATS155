---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red.

## The network-and-broadcast check stays red

- You wrote the host address from `office.txt` as the network. The network address has every host bit set to 0; take it from the `Network:` line of `ipcalc`.
- You assumed the network ends at `.255` of the same third octet. With a prefix shorter than `/24`, the broadcast address is in a later third octet.
- You ran `ipcalc` without the prefix. `ipcalc` then assumes `/24` and prints the wrong network.

## The host-range check stays red

- `hosts=` counts the usable hosts: 2^(32 − prefix) − 2, the `Hosts/Net:` value. The number of addresses is 2 higher.
- `first=` is the `HostMin:` value, not the network address.

## The interface-address check stays red

- The address was added without a prefix, so `office0` has a `/32`. Delete it with `sudo ip addr del <address>/32 dev office0` and add it again with the right prefix.
- The address was added with a different prefix, such as `/24`. Delete it with the prefix you used, then add it with the prefix from `office.txt`.
- The command was run without `sudo` and failed with `RTNETLINK answers: Operation not permitted`.

## The split check stays red

- You split into subnets that are 4 bits longer. Four subnets need 2 more bits, not 4.
- You gave `ipcalc` the host address instead of the network address. Split the network from the `Network:` line.
- You wrote the third subnet. `ipcalc` numbers the subnets from 1; the fourth one has ` 4.` above it.
