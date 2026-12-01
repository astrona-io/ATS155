# Splitting A Network

A team often receives one network and must share it out: one subnet for servers, one for laptops, one for printers. Cutting one network into smaller subnets of the same size is called subnetting. This page splits a network with `ipcalc`, then puts an address from one of the new subnets on an interface.

## Split a network with ipcalc

Take the network `192.168.155.0/24` and cut it into four equal subnets. Four subnets need 2 more network bits (2² = 4), so the new prefix is `/26`. Give `ipcalc` the network and the new prefix:

```sh
ipcalc -b 192.168.155.0/24 /26
```

```text
Address:   192.168.155.0
Netmask:   255.255.255.0 = 24
Wildcard:  0.0.0.255
=>
Network:   192.168.155.0/24
HostMin:   192.168.155.1
HostMax:   192.168.155.254
Broadcast: 192.168.155.255
Hosts/Net: 254                   Class C, Private Internet

Subnets after transition from /24 to /26

Netmask:   255.255.255.192 = 26
Wildcard:  0.0.0.63

 1.
Network:   192.168.155.0/26
HostMin:   192.168.155.1
HostMax:   192.168.155.62
Broadcast: 192.168.155.63
Hosts/Net: 62                    Class C, Private Internet

 2.
Network:   192.168.155.64/26
HostMin:   192.168.155.65
HostMax:   192.168.155.126
Broadcast: 192.168.155.127
Hosts/Net: 62                    Class C, Private Internet

 3.
Network:   192.168.155.128/26
HostMin:   192.168.155.129
HostMax:   192.168.155.190
Broadcast: 192.168.155.191
Hosts/Net: 62                    Class C, Private Internet

 4.
Network:   192.168.155.192/26
HostMin:   192.168.155.193
HostMax:   192.168.155.254
Broadcast: 192.168.155.255
Hosts/Net: 62                    Class C, Private Internet


Subnets:   4
Hosts:     248
```

The first block describes the whole network. Below it, `ipcalc` lists each new subnet with its own network address, host range and broadcast address. Each `/26` holds 64 addresses, so the subnets start at `.0`, `.64`, `.128` and `.192`. The last two lines count the subnets and their usable hosts: 4 × 62 = 248. Splitting costs addresses, because each subnet loses its own network and broadcast address.

![Diagram: the network 192.168.155.0/24 split into four /26 subnets that start at .0, .64, .128 and .192](images/subnet-split.svg)

The rule: each extra network bit doubles the number of subnets and halves their size. One extra bit gives two subnets, two bits give four, three bits give eight.

## Put an address on an interface

A subnet becomes real when an interface gets an address in it. Give `lab1` the first host address of the third subnet, `192.168.155.129`, with the prefix `/26`. Changing an interface needs `sudo`:

```sh
sudo ip addr add 192.168.155.129/26 dev lab1
```

The command prints nothing when it works. Check the address:

```sh
ip -4 -br addr show lab1
```

```text
lab1             UNKNOWN        192.168.155.129/26
```

The kernel also adds a route for the whole subnet. The routing table is the list of rules the kernel uses to decide where each packet goes, and `ip route` prints it:

```sh
ip route
```

```text
default via 10.0.2.2 dev enp0s1 proto dhcp src 10.0.2.15 metric 100
10.0.2.0/24 dev enp0s1 proto kernel scope link src 10.0.2.15 metric 100
192.168.155.128/26 dev lab1 proto kernel scope link src 192.168.155.129
```

The new line says that every address in `192.168.155.128/26` is reached directly through `lab1`. `proto kernel` means the kernel made the route from the address. The name of the network card can differ on your playground. `ip route get` asks the kernel which way it would send a packet to one address:

```sh
ip route get 192.168.155.140
```

```text
192.168.155.140 dev lab1 src 192.168.155.129 uid 1000
    cache
```

`192.168.155.140` is inside the new subnet, so the kernel would send it out of `lab1`. Now try an address from the fourth subnet:

```sh
ip route get 192.168.155.200
```

```text
192.168.155.200 via 10.0.2.2 dev enp0s1 src 10.0.2.15 uid 1000
    cache
```

`192.168.155.200` is outside `192.168.155.128/26`, so the kernel would send it to the gateway `10.0.2.2`, the router for every other network. This is the decision from the start of the module: the prefix decides which addresses are local.

The address lasts until the next reboot. To undo the change, delete the address with the same value and prefix:

```sh
sudo ip addr del 192.168.155.129/26 dev lab1
```

The kernel removes the subnet route with it, and `ip -4 -br addr show lab1` prints nothing again.

> [!NOTE]
> On Fedora and RHEL, NetworkManager owns most interfaces. `ip addr add` still works for a test, but a lasting address goes in with `nmcli connection modify <name> ipv4.addresses 192.168.155.129/26`. On Ubuntu, lasting addresses go in a netplan file in `/etc/netplan/`.

You can now split a network into equal subnets with `ipcalc`, give an interface an address with its prefix, and see the route the kernel adds for it. The lab that follows asks you to do both for a network of your own.

## Common pitfalls

> [!WARNING]
> - Without the prefix, `sudo ip addr add 192.168.155.129 dev lab1` adds `192.168.155.129/32`: one address with no subnet, and no subnet route.
> - Delete an address with the same prefix you added it with.
> - Subnets of one split never overlap. If two of your subnets share addresses, the new prefix or a start address is wrong.
