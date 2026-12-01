---
title: Why Each Step Works
order: 1
summary: Why the host lost its routes and ::1, how each fix works, and what the checks compare.
---

# Why Each Step Works

This page explains why each repair works and what the checks compare. Read it after you finished the lab, or when a check stays red and you want to know why.

## Why the terminal keeps working

Without a default route, the host can reach only its local subnets. Your terminal connection comes in from the gateway address, which is on the subnet of the network card, so the replies still find their way. Every address outside the local subnets fails with `Network is unreachable`, because no route matches it.

## Why ip route get finds the interface

The gateway must be on a local subnet. `ip route get <gateway>` asks the kernel which route matches the gateway address. The answer is a subnet route without `via`, and its `dev` is the interface to use for the default route. Giving a gateway that no subnet route matches fails with `Error: Nexthop has invalid gateway.`.

## Why ::1 disappears

The kernel setting `net.ipv6.conf.lo.disable_ipv6` switches IPv6 off for the loopback interface only. With the value `1`, the kernel removes `::1` from `lo`, and `ping ::1` has no address to send from. With `0`, the kernel adds `::1/128` back at once. A value set with `sysctl -w` lasts until the next reboot.

## Why the link-local address is on every interface

Every interface with IPv6 switched on gives itself a link-local address from `fe80::/10`, without any server. `scope link` in `ip -6 addr` selects these addresses.

## What the checks compare

The checks read the gateway and the interface from a copy that only root can read, saved before setup removed the route. The route check looks for a default route with that gateway and that interface. The loopback check needs `::1` on `lo` and an answer from `ping -6 -c 1 ::1`. The report check compares the `linklocal=` value, with or without `/64`, with the link-local addresses of that interface.
