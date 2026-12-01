---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red.

## The default-route check stays red

- The route uses another interface, such as a second network card. Delete it with `sudo ip route del default` and the same words you added it with, then add it on the interface that `ip route get <gateway>` names.
- The command was run without `sudo` and failed with `RTNETLINK answers: Operation not permitted`.
- The gateway was typed wrong. Copy it from `network.txt`.

## The ipv6-loopback check stays red

- You read the value with `sysctl net.ipv6.conf.lo.disable_ipv6` but did not set it to `0`.
- You set the value for another interface, such as `net.ipv6.conf.all.disable_ipv6`. Set it for `lo`.
- You added `::1` by hand on another interface. The address must be on `lo`.

## The link-local-report check stays red

- You reported the address of `lo` or of another interface. Use the interface from the default route.
- You reported a global address. A link-local address starts with `fe80::`.
- The line has a typo in the key; it must be `linklocal=`.
