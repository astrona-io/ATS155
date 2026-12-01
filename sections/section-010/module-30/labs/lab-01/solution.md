# Repair A Host's Network Settings — Solution

You solve this lab with `ip route`, `sysctl` and `ip -6 addr`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The outputs below come from one lab VM. The interface name and the link-local address can differ on yours; use your own values.

## Step 1: look at the starting state

Move into the work folder and read the gateway:

```sh
cd ~/repair-155-010-03-01
cat network.txt
```

```text
gateway=10.0.2.2
```

Print the routing table:

```sh
ip route
```

```text
10.0.2.0/24 dev enp0s1 proto kernel scope link src 10.0.2.15 metric 100
```

There is no `default` line. Your VM can show more routes, for other interfaces.

## Step 2: add the default route (check `default-route`)

Ask the kernel which interface reaches the gateway:

```sh
ip route get 10.0.2.2
```

```text
10.0.2.2 dev enp0s1 src 10.0.2.15 uid 1000
    cache
```

The word after `dev` is the interface. Add the default route through the gateway on that interface:

```sh
sudo ip route add default via 10.0.2.2 dev enp0s1
ip route show default
```

```text
default via 10.0.2.2 dev enp0s1
```

## Step 3: bring back ::1 (check `ipv6-loopback`)

Test the loopback address and read the setting that switches IPv6 off:

```sh
ping -c 1 ::1
sysctl net.ipv6.conf.lo.disable_ipv6
```

```text
ping: connect: Network is unreachable
net.ipv6.conf.lo.disable_ipv6 = 1
```

The value `1` means IPv6 is switched off on `lo`. Switch it back on:

```sh
sudo sysctl -w net.ipv6.conf.lo.disable_ipv6=0
```

```text
net.ipv6.conf.lo.disable_ipv6 = 0
```

Test again:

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

## Step 4: report the link-local address (check `link-local-report`)

List the link-local IPv6 addresses of the interface from step 2:

```sh
ip -6 -br addr show dev enp0s1 scope link
```

```text
enp0s1           UP             fe80::5054:ff:fe12:3456/64
```

Write the address to `report.txt`, with your own value:

```sh
echo 'linklocal=fe80::5054:ff:fe12:3456' > report.txt
cat report.txt
```

The prefix length `/64` after the address is optional.

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> - Add the route on the interface that reaches the gateway. A default route through another interface does not pass.
> - A gateway that is not on the subnet of the interface you name fails with `Error: Nexthop has invalid gateway.`. Check the interface with `ip route get` first.
> - Report the `fe80::` address, not `::1` and not an address of another interface.
