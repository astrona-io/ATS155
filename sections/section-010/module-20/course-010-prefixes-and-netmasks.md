# Prefixes And Netmasks

A host must decide, for every packet it sends, whether the receiver is on its own network or somewhere else. It cannot ask anyone; it decides from its own address and prefix length. This page shows how the prefix length splits an address into a network part and a host part, and how the same split is written as a netmask.

## The network part and the host part

Start with one address and look at its bits. `ipcalc` prints the address in binary and marks the split with a space:

```sh
ipcalc 192.168.155.70/26
```

```text
Address:   192.168.155.70       11000000.10101000.10011011.01 000110
Netmask:   255.255.255.192 = 26 11111111.11111111.11111111.11 000000
Wildcard:  0.0.0.63             00000000.00000000.00000000.00 111111
=>
Network:   192.168.155.64/26    11000000.10101000.10011011.01 000000
HostMin:   192.168.155.65       11000000.10101000.10011011.01 000001
HostMax:   192.168.155.126      11000000.10101000.10011011.01 111110
Broadcast: 192.168.155.127      11000000.10101000.10011011.01 111111
Hosts/Net: 62                    Class C, Private Internet
```

On a terminal, `ipcalc` prints these lines in colour. Look at the first line. The prefix length is `/26`, so the first 26 bits of the address are the network part. They are the same for every host on this network. The last 6 bits, after the space, are the host part. They name one host inside the network.

![Diagram: the 32 bits of 192.168.155.70/26 split into 26 network bits and 6 host bits; the netmask has a 1 for every network bit and a 0 for every host bit](images/network-host-split.svg)

A subnet is a network that is described by an address and a prefix length, such as `192.168.155.64/26`. Every address whose first 26 bits match belongs to it. Writing a network this way, with a slash and a prefix length of any size, is called CIDR notation (Classless Inter-Domain Routing). It replaced the fixed classes A, B and C in 1993.

## The netmask

The second line of the output is the netmask: the same split written as an address. It has a 1 for every network bit and a 0 for every host bit. `/26` means 26 ones followed by 6 zeros, which is `255.255.255.192`. Older tools and configuration files use the netmask; `ip` uses the prefix length. You need to read both.

| Prefix | Netmask | Host bits |
| --- | --- | --- |
| `/8` | `255.0.0.0` | 24 |
| `/16` | `255.255.0.0` | 16 |
| `/20` | `255.255.240.0` | 12 |
| `/24` | `255.255.255.0` | 8 |
| `/26` | `255.255.255.192` | 6 |
| `/28` | `255.255.255.240` | 4 |
| `/30` | `255.255.255.252` | 2 |

Inside one octet, a netmask can only take these values: 0, 128, 192, 224, 240, 248, 252, 254 and 255. Each step adds one more bit with the value 128, 64, 32 and so on.

`ipcalc` also accepts the netmask in place of the prefix length:

```sh
ipcalc -b 10.20.30.40/255.255.255.240
```

```text
Address:   10.20.30.40
Netmask:   255.255.255.240 = 28
Wildcard:  0.0.0.15
=>
Network:   10.20.30.32/28
HostMin:   10.20.30.33
HostMax:   10.20.30.46
Broadcast: 10.20.30.47
Hosts/Net: 14                    Class A, Private Internet
```

The `-b` option leaves out the binary columns. The line `255.255.255.240 = 28` converts the netmask to its prefix length. The `Wildcard` line is the netmask with every bit flipped. Some firewalls and routers use it; you can ignore it for now.

## Same subnet or not

Two addresses are on the same subnet when their network parts are equal. `192.168.155.70/26` is on the network `192.168.155.64/26`. Is `192.168.155.130` on it too? Ask `ipcalc` with the same prefix:

```sh
ipcalc -b 192.168.155.130/26
```

```text
Address:   192.168.155.130
Netmask:   255.255.255.192 = 26
Wildcard:  0.0.0.63
=>
Network:   192.168.155.128/26
HostMin:   192.168.155.129
HostMax:   192.168.155.190
Broadcast: 192.168.155.191
Hosts/Net: 62                    Class C, Private Internet
```

The `Network:` line says `192.168.155.128/26`, not `192.168.155.64/26`. The two hosts are on different subnets, even though their first three octets are the same. They must send their packets through a router to reach each other.

> [!NOTE]
> On Fedora and RHEL, NetworkManager stores addresses with their prefix length, such as `192.168.155.70/26`. Older configuration files in `/etc/sysconfig/network-scripts/` used a `NETMASK=` line instead.

You can now split an address into its network part and host part, convert between a prefix length and a netmask, and test whether two addresses share a subnet. The next step is to find the edges of a subnet: its first, last and broadcast addresses.

## Common pitfalls

> [!WARNING]
> - The same first three octets do not mean the same subnet. With a prefix longer than `/24`, the fourth octet decides too.
> - A netmask octet can only be 0, 128, 192, 224, 240, 248, 252, 254 or 255. `255.255.255.100` is not a netmask.
> - A longer prefix means a smaller network: `/26` has fewer hosts than `/24`.
