---
title: Common Mistakes
order: 2
summary: The mistakes that keep a check red in this lab, and how to fix each one.
---

# Common Mistakes

Each mistake below keeps one check red. The fix is always one line in `classes.txt`.

## The private check stays red

A `172` address with a second octet above 31, such as `172.40.1.1`, is not private, and the list never has one. Check that every `172.16` to `172.31` address says `private`. A `192.168` address is private too; do not mix it up with `192.0.2`, which is a documentation range.

## The loopback or link-local check stays red

You may have labelled only `127.0.0.1` as loopback in your head and called another `127` address something else. Every address that starts with `127` is loopback. A `169.254` address is `link-local`, written with a hyphen.

## The documentation check stays red

`ipcalc` prints no mark for documentation addresses, so they can look public. Every address in `192.0.2.0/24`, `198.51.100.0/24` or `203.0.113.0/24` is `documentation`.

## The shared or multicast check stays red

`100.64` to `100.127` is shared. Multicast starts with any first octet from 224 to 239, not only `224`.

## A line has the wrong form

Each line needs the address, an equals sign and the kind, such as `10.37.211.41=private`, with no spaces inside the address and no quotes. Print the file with `cat classes.txt` and fix it with `nano classes.txt`.
