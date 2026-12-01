# Gateways And IPv6

A host can reach the hosts on its own subnet directly. Every other address, from a server in the next building to a website, is reached through a router on the local network: the default gateway. When the gateway is missing or wrong, a host can still talk to its neighbours but to nothing beyond them.

This module teaches how a Linux host chooses between its routes, and how to read and repair its default route. It then introduces IPv6, the newer version of the internet protocol, with its longer addresses and the ranges you meet on every Linux host.

## What you will learn

After this module, you can:

- read the routing table with `ip route` and find the default gateway;
- ask the kernel which route it uses for an address with `ip route get`;
- explain how the most specific route and the metric decide between routes;
- remove and add a default route, and undo the change;
- read, shorten and classify IPv6 addresses, and test the IPv6 loopback address `::1`.

## How the module is laid out

You start with **The Default Gateway**, which reads the routing table and repairs a default route. **IPv6 Addresses** explains the format of IPv6 addresses, the ranges you meet on Linux, and how to test them with `ping`. A graded lab follows: you repair the network settings of a host.

## Before you start

You should be able to read an IPv4 address with its prefix length and tell whether two addresses are on the same subnet. Reading routes needs no special rights; changing them needs `sudo`.

## Your playground

Your playground is a small Ubuntu 24.04 virtual machine. Besides its network card, it has a practice interface `lab0` with the address `192.168.155.10/24`: a dummy interface, which exists only in software and is joined to no network.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
