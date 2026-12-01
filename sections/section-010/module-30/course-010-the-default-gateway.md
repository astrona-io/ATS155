# The Default Gateway

For every packet, the kernel looks up the destination address in its routing table: the list of rules that says where each packet goes. Most packets of a host leave through one rule, the default route, which points to the default gateway. This page reads the routing table, shows how the kernel picks one rule, and repairs a missing default route.

## Read the routing table

`ip route` prints the IPv4 routing table:

```sh
ip route
```

```text
default via 10.0.2.2 dev enp0s1 proto dhcp src 10.0.2.15 metric 100
10.0.2.0/24 dev enp0s1 proto kernel scope link src 10.0.2.15 metric 100
192.168.155.0/24 dev lab0 proto kernel scope link src 192.168.155.10
```

Each line is one route. The name of the network card can differ on your playground. Read the first line word by word:

- `default` is the destination. It means every address that no other route matches; it is the same as `0.0.0.0/0`.
- `via 10.0.2.2` is the gateway: the router that receives these packets. A gateway must be on a local subnet, so the host can reach it directly.
- `dev enp0s1` is the interface the packets leave through.
- `proto dhcp` says how the host learned the route: from a DHCP server, together with its address.
- `src 10.0.2.15` is the address the host puts on the packets as sender.
- `metric 100` is the cost of the route. When two routes match equally well, the lower metric wins.

The other two lines have no `via`. They are the routes the kernel adds for every address on an interface, marked `proto kernel`. `scope link` means the destinations are on the link itself: the host sends to them directly, without a gateway.

![Diagram: a host with three routes; packets to 10.0.2.0/24 and 192.168.155.0/24 go out directly, and every other packet goes to the gateway 10.0.2.2, which forwards it to other networks](images/default-gateway.svg)

## Which route wins

A destination can match several routes. The default route matches every address, and a subnet route matches only some. The kernel takes the most specific match: the route with the longest prefix. `ip route get` shows its choice for one address:

```sh
ip route get 192.0.2.10
```

```text
192.0.2.10 via 10.0.2.2 dev enp0s1 src 10.0.2.15 uid 1000
    cache
```

`192.0.2.10` matches only the default route, so the packet goes to the gateway. Now an address on the subnet of the network card:

```sh
ip route get 10.0.2.40
```

```text
10.0.2.40 dev enp0s1 src 10.0.2.15 uid 1000
    cache
```

`10.0.2.0/24` matches with 24 bits and the default route with 0, so the subnet route wins and there is no `via`. The same happens for `lab0`:

```sh
ip route get 192.168.155.20
```

```text
192.168.155.20 dev lab0 src 192.168.155.10 uid 1000
    cache
```

`uid 1000` is the user who asked, and `cache` is a detail of how the kernel stores the answer. You can ignore both.

## Two default routes and the metric

When two routes have the same prefix, the metric decides. Add a second default route through a gateway on `lab0`, with a higher metric. Changing routes needs `sudo`:

```sh
sudo ip route add default via 192.168.155.1 dev lab0 metric 500
ip route show default
```

```text
default via 10.0.2.2 dev enp0s1 proto dhcp src 10.0.2.15 metric 100
default via 192.168.155.1 dev lab0 metric 500
```

Both routes match every address equally well, so the lower metric, 100, wins. `ip route get 192.0.2.10` still answers `via 10.0.2.2`. Remove the second route with the same words you added it with:

```sh
sudo ip route del default via 192.168.155.1 dev lab0 metric 500
```

## A host without a default route

Remove the default route and see what breaks. Your connection to the playground comes in from the gateway address `10.0.2.2`, which is on the local subnet, so it keeps working without a default route:

```sh
sudo ip route del default
ip route show default
```

The second command prints nothing: there is no default route. Any address outside the local subnets is now unreachable:

```sh
ping -c 1 192.0.2.10
```

```text
ping: connect: Network is unreachable
```

`ip route get 192.0.2.10` fails the same way, with `RTNETLINK answers: Network is unreachable`. The host gives up before it sends anything, because no route matches. Put the default route back:

```sh
sudo ip route add default via 10.0.2.2 dev enp0s1
ip route show default
```

```text
default via 10.0.2.2 dev enp0s1
```

The route works as before. It has no `proto dhcp` and no metric, because you added it by hand; the metric is then 0. The route lasts until the next reboot.

> [!NOTE]
> On Fedora and RHEL, NetworkManager stores the gateway in the connection profile: `nmcli connection modify <name> ipv4.gateway 10.0.2.2` makes it last after a reboot. `ip route` works the same on both systems.

> [!TIP]
> **Why this matters for Cloud Native:** every container and every Kubernetes pod has its own routing table, and most of them hold just a default route to one gateway. When a pod can reach its neighbours but nothing else, `ip route` inside the pod is the first thing to check.

You can now read a routing table, find the route the kernel picks for an address, and repair a missing default route.

## Common pitfalls

> [!WARNING]
> - The gateway must be on a local subnet. `sudo ip route add default via 172.16.0.1` fails with `Error: Nexthop has invalid gateway.` when no interface is on that subnet.
> - Without `sudo`, route changes fail with `RTNETLINK answers: Operation not permitted`.
> - `Network is unreachable` means no route matched. It does not mean the remote host is down.
> - Delete a route with the same destination, gateway and metric you added it with.
