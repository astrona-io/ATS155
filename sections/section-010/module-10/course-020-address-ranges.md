# Address Ranges

Not every IPv4 address can be used everywhere. Some addresses work only inside one host, some only on one link, and some are kept for examples in books and never appear on a real network. When you see an address in a log or a configuration file, its range tells you at once where the packet can go. This page lists the ranges that have a special meaning and shows how to recognise them.

## Private addresses

Start with the address of your own playground: `10.0.2.15`. It is a private address. RFC 1918 keeps three ranges for private networks: networks inside a home, an office or a data centre. Anyone may use them, and many networks use the same ones, so routers on the internet do not forward packets with these addresses. A host with a private address reaches the internet through a router that rewrites its address to a public one. This rewrite is called NAT (Network Address Translation).

| Range | First address | Last address |
| --- | --- | --- |
| `10.0.0.0/8` | `10.0.0.0` | `10.255.255.255` |
| `172.16.0.0/12` | `172.16.0.0` | `172.31.255.255` |
| `192.168.0.0/16` | `192.168.0.0` | `192.168.255.255` |

The middle range is the one people get wrong. It covers `172.16` to `172.31`, not every address that starts with `172`. `ipcalc` marks a private address with `Private Internet` on its last line. The `-b` option leaves out the binary columns:

```sh
ipcalc -b 172.31.200.9/12
```

```text
Address:   172.31.200.9
Netmask:   255.240.0.0 = 12
Wildcard:  0.15.255.255
=>
Network:   172.16.0.0/12
HostMin:   172.16.0.1
HostMax:   172.31.255.254
Broadcast: 172.31.255.255
Hosts/Net: 1048574               Class B, Private Internet
```

The address one step outside the range has no such mark:

```sh
ipcalc -b 172.32.0.9/12
```

```text
Address:   172.32.0.9
Netmask:   255.240.0.0 = 12
Wildcard:  0.15.255.255
=>
Network:   172.32.0.0/12
HostMin:   172.32.0.1
HostMax:   172.47.255.254
Broadcast: 172.47.255.255
Hosts/Net: 1048574               Class B
```

`172.32.0.9` is a public address: an address that is unique on the internet and that routers forward. Every address outside the special ranges on this page is public.

## Addresses that stay in one place

Two ranges never leave a small area. The loopback range `127.0.0.0/8` stays inside the host. A packet to `127.0.0.1` goes from the host back to itself through the loopback interface `lo`, so a program can reach a server on the same machine without any network. RFC 1122 says that no packet with a loopback address may appear on a network.

```sh
ipcalc -b 127.0.0.1/8
```

```text
Address:   127.0.0.1
Netmask:   255.0.0.0 = 8
Wildcard:  0.255.255.255
=>
Network:   127.0.0.0/8
HostMin:   127.0.0.1
HostMax:   127.255.255.254
Broadcast: 127.255.255.255
Hosts/Net: 16777214              Class A, Loopback
```

The link-local range `169.254.0.0/16` works only on one link: the hosts that share one cable, one switch or one virtual network. A host gives itself an address in this range when it finds no DHCP server (Dynamic Host Configuration Protocol, the service that hands out addresses). RFC 3927 describes it, and routers never forward these packets. `ipcalc` calls it `APIPA` (Automatic Private IP Addressing), the name Windows uses:

```sh
ipcalc -b 169.254.10.20/16
```

```text
Address:   169.254.10.20
Netmask:   255.255.0.0 = 16
Wildcard:  0.0.255.255
=>
Network:   169.254.0.0/16
HostMin:   169.254.0.1
HostMax:   169.254.255.254
Broadcast: 169.254.255.255
Hosts/Net: 65534                 Class B, APIPA
```

When a laptop shows a `169.254` address, it asked for an address and got no answer. That is a sign of a DHCP problem, not a working network.

## Ranges for examples, providers and groups

Three more ranges have a special job. The picture below collects every range on this page.

![Diagram: the private, loopback, link-local, documentation, shared and multicast ranges of IPv4 with their RFCs](images/address-ranges.svg)

RFC 5737 keeps three documentation ranges for examples in books, manuals and courses: `192.0.2.0/24`, `198.51.100.0/24` and `203.0.113.0/24`. No real host uses them, so an example can never send traffic to a stranger by mistake. This course uses them for every example of a remote host. `ipcalc` 0.51 does not know them; its last line for `192.0.2.10/24` says only `Class C`.

RFC 6598 keeps the shared range `100.64.0.0/10` for internet providers. A provider that runs out of public addresses gives its customers addresses from this range and translates them at its edge. The range covers `100.64.0.0` to `100.127.255.255`; `ipcalc` does not mark it either.

The multicast range `224.0.0.0/4` covers `224.0.0.0` to `239.255.255.255`. A multicast address names a group of hosts, not one interface: one packet reaches every host that joined the group. `ipcalc` marks it as `Class D, Multicast`. For example, `224.0.0.251` is the group that hosts use to find each other by name on a local network.

## Telling them apart

To classify an address, look at its first octets and check the ranges in this order:

| First octets | Kind |
| --- | --- |
| `127` | loopback |
| `10`, `172.16` to `172.31`, `192.168` | private |
| `169.254` | link-local |
| `192.0.2`, `198.51.100`, `203.0.113` | documentation |
| `100.64` to `100.127` | shared |
| `224` to `239` | multicast |
| anything else | public |

> [!TIP]
> **Why this matters for cloud native:** Kubernetes gives pods and Services addresses from private ranges, such as `10.244.0.0/16` for pods. Cloud servers also read their settings from the link-local address `169.254.169.254`. When you know the ranges, you can tell a pod address, a node address and a cloud service address apart in a log.

You can now recognise the private, loopback, link-local, documentation, shared and multicast ranges, and use `ipcalc` to check an address. The lab that follows asks you to classify a list of addresses.

## Common pitfalls

> [!WARNING]
> - `172.16.0.0/12` ends at `172.31.255.255`. `172.32.0.9` and `172.15.0.9` are public addresses.
> - `ipcalc` 0.51 marks private, loopback, link-local and multicast addresses, but not the documentation or shared ranges. No mark does not always mean public.
> - A `169.254` address on an interface means the host got no answer from a DHCP server. It is not a normal private address.
