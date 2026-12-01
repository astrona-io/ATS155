# IPv6 Addresses

IPv4 has about 4.3 billion addresses, fewer than the devices on the internet today. IPv6, version 6 of the internet protocol, solves this with 128-bit addresses. Every Linux host speaks IPv6 next to IPv4, even when you never set it up, so you meet IPv6 addresses in the output of almost every network command. This page shows how to read them, which ranges you meet, and how to test them.

## Read an IPv6 address

An IPv6 address is a 128-bit number. People write it as eight groups of four hexadecimal digits, separated by colons. Hexadecimal digits run from `0` to `9` and `a` to `f`, and each one stands for 4 bits, so each group holds 16 bits. A full address looks like this:

```text
2001:0db8:0155:0000:0000:0000:0000:0010
```

Two rules make it shorter. RFC 5952 sets the standard short form:

1. Leave out the leading zeros of each group: `0db8` becomes `db8`, `0010` becomes `10` and `0000` becomes `0`.
2. Replace one run of groups that are all zero with `::`. Use it only once in an address, because a reader could not tell how many groups each `::` stands for.

Applied to the address above, both rules give:

```text
2001:db8:155::10
```

Like IPv4, IPv6 uses a prefix length. Almost every IPv6 subnet is a `/64`: the first 64 bits name the network, and the last 64 bits name the host.

![Diagram: the IPv6 address 2001:db8:155::10 written in full as eight groups of 16 bits; the first four groups are the /64 network part and the last four groups are the host part](images/ipv6-address.svg)

## The ranges you meet on Linux

List the IPv6 addresses of the playground:

```sh
ip -6 -br addr
```

```text
lo               UNKNOWN        ::1/128
enp0s1           UP             fe80::5054:ff:fe12:3456/64
lab0             UNKNOWN        fe80::ff:fe00:155/64
```

Your playground can show more addresses on its network card, such as one that the virtual network hands out. Two kinds appear on every Linux host:

- `::1/128` is the loopback address: 127 zero bits and a single 1. Like `127.0.0.1`, a packet sent to it never leaves the host. IPv6 has exactly one loopback address.
- `fe80::` addresses are link-local. Every interface that has IPv6 switched on gives itself one, often built from its MAC address, without any server. Link-local addresses work only on their own link and are never routed. They come from the range `fe80::/10`.

Other ranges you meet:

| Range | Kind |
| --- | --- |
| `::1/128` | loopback |
| `fe80::/10` | link-local |
| `fc00::/7`, used as `fd00::/8` | unique local: private addresses for one site, like RFC 1918 |
| `2001:db8::/32` | documentation, for examples only |
| `2000::/3` | global unicast: public addresses |
| `ff00::/8` | multicast |

## Test the IPv6 loopback address

`ping` works with IPv6 addresses too. Test the loopback address:

```sh
ping -c 1 ::1
```

```text
PING ::1 (::1) 56 data bytes
64 bytes from ::1: icmp_seq=1 ttl=64 time=0.020 ms

--- ::1 ping statistics ---
1 packets transmitted, 1 received, 0% packet loss, time 0ms
rtt min/avg/max/mdev = 0.020/0.020/0.020/0.000 ms
```

When `ping ::1` fails, IPv6 is switched off on the loopback interface. A kernel setting controls it per interface; `1` means switched off. Read it with `sysctl`:

```sh
sysctl net.ipv6.conf.lo.disable_ipv6
```

On a working host, it prints `net.ipv6.conf.lo.disable_ipv6 = 0`. With the value `1`, `ip -br addr show lo` lists only `127.0.0.1/8`, and `ping -c 1 ::1` fails with `ping: connect: Network is unreachable`. Setting it back to `0` with `sudo sysctl -w net.ipv6.conf.lo.disable_ipv6=0` brings `::1/128` back. A value set with `sysctl -w` lasts until the next reboot.

## Add an IPv6 address

Give `lab0` an address from the documentation range. As with IPv4, `sudo ip addr add` takes the address with its prefix length:

```sh
sudo ip -6 addr add 2001:db8:155::10/64 dev lab0
ip -6 addr show lab0
```

```text
3: lab0: <BROADCAST,NOARP,UP,LOWER_UP> mtu 1500 qdisc noqueue state UNKNOWN group default qlen 1000
    inet6 2001:db8:155::10/64 scope global
       valid_lft forever preferred_lft forever
    inet6 fe80::ff:fe00:155/64 scope link
       valid_lft forever preferred_lft forever
```

The interface now has two IPv6 addresses: the new one with `scope global` and the link-local one with `scope link`. IPv6 interfaces normally have several addresses. `ip -6 route` prints the IPv6 routing table:

```sh
ip -6 route
```

```text
2001:db8:155::/64 dev lab0 proto kernel metric 256 pref medium
fe80::/64 dev enp0s1 proto kernel metric 256 pref medium
fe80::/64 dev lab0 proto kernel metric 256 pref medium
```

As with IPv4, the kernel added a route for the new subnet. Your playground can show more routes here, such as an IPv6 default route. `ping -c 1 2001:db8:155::10` now gets an answer from the host itself. Remove the address with the same value and prefix:

```sh
sudo ip -6 addr del 2001:db8:155::10/64 dev lab0
```

> [!NOTE]
> On Fedora and RHEL, IPv6 is switched on by default as on Ubuntu, and `ip -6` and `ping` work the same. NetworkManager stores lasting IPv6 addresses with `nmcli connection modify <name> ipv6.addresses <address>/<prefix>`.

> [!TIP]
> **Why this matters for cloud native:** Kubernetes clusters can run IPv4 and IPv6 side by side, called dual-stack, and give every pod an address of each kind. Many programs also try `::1` before `127.0.0.1` when they connect to `localhost`, so a host with IPv6 switched off on loopback can break local health checks.

You can now read and shorten an IPv6 address, name its range, test the loopback address, and add and remove an IPv6 address.

## Common pitfalls

> [!WARNING]
> - Use `::` only once in an address. `2001::155::10` is not valid.
> - Link-local `fe80::` addresses are on every interface and work only on one link. Do not use them to reach another network.
> - `ping ::1` failing does not mean the network is broken. Check `net.ipv6.conf.lo.disable_ipv6` first.
> - `2001:db8::/32` is for examples and documentation only, like `192.0.2.0/24` in IPv4.
