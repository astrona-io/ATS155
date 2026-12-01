# IPv4 Addresses

An IP address (Internet Protocol address) is a number that names one interface on a network. Every packet carries two of them: the address of the sender and the address of the receiver. Before you can plan a network or find out why a host is unreachable, you must be able to read these numbers and know what each kind of address is for.

This module looks at IPv4, version 4 of the Internet Protocol, which most networks still use. You read an address in decimal and in binary, and you learn the address ranges that have a special meaning.

## What you will learn

After this module, you can:

- explain that an IPv4 address is 32 bits, written as four octets in dotted decimal;
- convert an octet between decimal and binary;
- read the IPv4 addresses of a host with `ip addr`;
- tell private, loopback, link-local, documentation, shared and multicast addresses apart;
- use `ipcalc` to show an address in binary and to name its range.

## How the module is laid out

You start with **The Parts Of An IPv4 Address**, which reads an address in decimal and binary. **Address Ranges** lists the ranges with a special meaning and how to recognise them. A graded lab follows: you classify a list of addresses.

## Before you start

You should be able to list the interfaces of a host with `ip addr` and find the line that starts with `inet`. Every command in this module only reads; none of them changes the host.

## Your playground

Your playground is a small Ubuntu 24.04 virtual machine with `ipcalc` installed. `ipcalc` is a small program that prints an IPv4 address and its network in decimal and binary. Besides its network card, the machine has a practice interface `lab0`: a dummy interface, which exists only in software and is joined to no network. `lab0` has the address `192.168.155.10/24`.

Start your playground now and keep it running while you read:

<!-- astrona:playground -->
