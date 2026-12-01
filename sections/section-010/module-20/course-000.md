# Subnets And CIDR

Two hosts can talk directly only when they are on the same network. Every IPv4 address therefore carries a second piece of information: which part of it names the network. That piece is the prefix length, such as `/24` or `/26`. When you plan a network, give a host an address or wonder why two hosts cannot reach each other, you work with prefixes.

This module teaches CIDR (Classless Inter-Domain Routing), the way modern networks write and size subnets. You calculate subnets by hand and with `ipcalc`, and you give an interface an address in a subnet.

## What you will learn

After this module, you can:

- explain the network part and the host part of an address, and convert a prefix length to a netmask;
- find the network address, the broadcast address, the first and last host and the number of hosts of a subnet;
- check with `ipcalc` whether two addresses are in the same subnet;
- split a network into smaller subnets with `ipcalc`;
- give an interface an address with `sudo ip addr add` and remove it again.

## How the module is laid out

You start with **Prefixes And Netmasks**, which splits an address into its network and host parts. **Network, Broadcast And Hosts** finds the edges of a subnet and counts its hosts. **Splitting A Network** cuts a network into smaller subnets and puts an address on an interface. A graded lab follows: you plan a subnet and configure an interface.

## Before you start

You should be able to read an IPv4 address as four octets and convert an octet between decimal and binary. Reading commands need no special rights; adding an address to an interface needs `sudo`.

## Your playground

Your playground is a small Ubuntu 24.04 virtual machine with `ipcalc` installed. `ipcalc` prints the network, the broadcast address and the host range of any address and prefix. Besides its network card, the machine has a practice interface `lab1`: a dummy interface, which exists only in software and is joined to no network. `lab1` is switched on and has no IPv4 address yet.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
