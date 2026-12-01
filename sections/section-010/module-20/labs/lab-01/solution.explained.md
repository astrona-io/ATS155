---
title: Why Each Step Works
order: 1
summary: How the prefix length decides every value in subnet.txt, and what the checks compare.
---

# Why Each Step Works

This page explains where each value in `subnet.txt` comes from and what the checks compare. Read it after you finished the lab, or when a check stays red and you want to know why.

## The prefix decides the network

`office.txt` names one host, not the network. The prefix length `/22` says that the first 22 bits are the network part. The third octet `37` is `00100101` in binary; a `/22` keeps its first 6 bits, `001001`, and sets the last 2 bits to 0. That gives `00100100`, which is 36, so the network address is `172.20.36.0`. Setting all 10 host bits to 1 gives the broadcast address `172.20.39.255`.

## Counting hosts

A `/22` leaves 32 − 22 = 10 host bits, so the network has 2¹⁰ = 1024 addresses. The network address and the broadcast address are not usable, so 1022 hosts remain. The first host is one above the network address, and the last host is one below the broadcast address.

## The address on the interface

`sudo ip addr add 172.20.36.1/22 dev office0` gives the interface both the address and the prefix length. From the prefix, the kernel knows that the whole `172.20.36.0/22` network is reached through `office0`, and it adds this route:

```text
172.20.36.0/22 dev office0 proto kernel scope link src 172.20.36.1
```

Without the prefix, the interface would get `/32`, and the kernel would treat every other office host as a remote network.

## The split

Four subnets need 2 more network bits, because 2² = 4. Each new `/24` holds a quarter of the 1024 addresses, so the subnets start at `.36.0`, `.37.0`, `.38.0` and `.39.0`. The fourth subnet ends at the broadcast address of the whole office network.

## What the checks compare

The checks read the office address from a copy that only root can read, so changing `office.txt` does not help. They work out the right values with the same rules and compare them with `subnet.txt` and with the IPv4 addresses of `office0`. An address in `subnet.txt` may be written with or without its prefix length; when a prefix length is there, it must be right.
