# IP Addressing

Every host on a network needs an address, and every packet carries the address of its sender and its receiver. When a connection fails, the first question is often an address question: is this address on my network, which router does the packet use, and is this address even reachable? This section teaches you to answer those questions.

The section starts with the IPv4 address itself. You learn how its 32 bits are written as four numbers, and which address ranges have a special meaning: private addresses, the loopback range, link-local addresses and the ranges kept for documentation.

Next, you learn how a prefix such as `/24` splits an address into a network part and a host part. You find the network address, the broadcast address and the host range of a subnet with `ipcalc`, and you split a network into smaller subnets.

Last, you learn how a host reaches other networks through its default gateway, and how to read and change the routing table with `ip route`. You also meet IPv6: how its 128-bit addresses are written and shortened, and how to test the IPv6 loopback address `::1`.

## What you will learn

When you finish this section, you will be able to:

- Read an IPv4 address in decimal and in binary.
- Tell private, loopback, link-local, documentation, shared and multicast addresses apart.
- Read a CIDR prefix and its netmask, and find the network, the broadcast address and the host range of a subnet with `ipcalc`.
- Split a network into smaller subnets and give an interface an address with `ip addr add`.
- Explain what a default gateway does, and read, add and delete routes with `ip route`.
- Read and shorten IPv6 addresses, and test the IPv6 loopback address with `ping`.
