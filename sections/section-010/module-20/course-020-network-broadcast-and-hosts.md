# Network, Broadcast And Hosts

When you give a host an address, you must pick one that is inside the subnet and free to use. Two addresses of every subnet are not free: the first one names the network, and the last one reaches every host at once. This page finds both, counts the hosts in between, and shows the two small subnets where the rules change.

## The edges of a subnet

Start with a subnet larger than one octet. A server has the address `172.16.40.200/20`:

```sh
ipcalc -b 172.16.40.200/20
```

```text
Address:   172.16.40.200
Netmask:   255.255.240.0 = 20
Wildcard:  0.0.15.255
=>
Network:   172.16.32.0/20
HostMin:   172.16.32.1
HostMax:   172.16.47.254
Broadcast: 172.16.47.255
Hosts/Net: 4094                  Class B, Private Internet
```

Read the lines below the arrow:

- `Network:` is the network address: the address with every host bit set to 0. It names the whole subnet, so no host may use it. Here it is `172.16.32.0`.
- `Broadcast:` is the broadcast address: the address with every host bit set to 1. A packet sent to it reaches every host on the subnet, so no host may use it either. Here it is `172.16.47.255`.
- `HostMin:` and `HostMax:` are the first and last addresses that a host may use: one above the network address and one below the broadcast address.
- `Hosts/Net:` is the number of usable host addresses.

The third octet shows why the edges are not always `.0` and `.255`. A `/20` prefix ends inside the third octet, after 4 of its 8 bits. Those 4 bits of `40` (`0010 1000`) are `0010`, which is 32, so the network starts at `172.16.32.0`. It covers 16 values of the third octet, `32` to `47`.

## Count the hosts

The number of addresses in a subnet is 2 to the power of the host bits. A `/20` prefix leaves 32 − 20 = 12 host bits, so the subnet has 2¹² = 4096 addresses. Take away the network address and the broadcast address, and 4094 hosts remain, as `ipcalc` printed.

| Prefix | Host bits | Addresses | Usable hosts |
| --- | --- | --- | --- |
| `/20` | 12 | 4096 | 4094 |
| `/24` | 8 | 256 | 254 |
| `/26` | 6 | 64 | 62 |
| `/28` | 4 | 16 | 14 |
| `/30` | 2 | 4 | 2 |

The rule: usable hosts = 2^(32 − prefix) − 2. Each step of one bit doubles or halves the size of the subnet.

![Diagram: the subnet 192.168.155.64/26 runs from the network address .64 through the hosts .65 to .126 up to the broadcast address .127](images/subnet-edges.svg)

## Two special prefixes

Two prefix lengths break the rule. A `/31` subnet has two addresses and no room for a network and a broadcast address. RFC 3021 lets both addresses be hosts, which saves addresses on a link between two routers:

```sh
ipcalc -b 10.0.2.14/31
```

```text
Address:   10.0.2.14
Netmask:   255.255.255.254 = 31
Wildcard:  0.0.0.1
=>
Network:   10.0.2.14/31
HostMin:   10.0.2.14
HostMax:   10.0.2.15
Hosts/Net: 2                     Class A, Private Internet, PtP Link RFC 3021
```

`PtP Link` means point-to-point link: a link with exactly two ends. A `/32` prefix names exactly one address and no network at all. It appears in routing tables as a host route, a route to one single host:

```sh
ipcalc -b 10.0.2.15/32
```

```text
Address:   10.0.2.15
Netmask:   255.255.255.255 = 32
Wildcard:  0.0.0.0
=>
Hostroute: 10.0.2.15
Hosts/Net: 1                     Class A, Private Internet
```

> [!TIP]
> **Why this matters for Cloud Native:** cloud networks and Kubernetes clusters are planned in subnets. A node that gets a `/24` pod range can run at most 254 pod addresses, and a cloud subnet that is too small stops new servers from starting. Counting hosts before you create a subnet avoids both.

You can now find the network address, the broadcast address and the host range of any subnet, and count its hosts with the formula or with `ipcalc`. The next step is to cut a network into smaller subnets.

## Common pitfalls

> [!WARNING]
> - The network address and the broadcast address are not host addresses. `192.168.155.64/26` and `192.168.155.127/26` are not valid addresses for a host.
> - The network does not always start at `.0`. With a prefix shorter or longer than `/24`, work it out or ask `ipcalc`.
> - A subnet with n host bits has 2ⁿ addresses but only 2ⁿ − 2 usable hosts, except for `/31` and `/32`.
