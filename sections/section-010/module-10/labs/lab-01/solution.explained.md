---
title: Why Each Step Works
order: 1
summary: Why each range has its kind, and what the checks compare.
---

# Why Each Step Works

This page explains why each address has its kind and what the checks compare. Read it after you finished the lab, or when a check stays red and you want to know why.

## Ranges, not single addresses

Each kind is a range of addresses, written as a network and a prefix length. `10.0.0.0/8` means every address whose first 8 bits match `10`, so the first octet decides. `172.16.0.0/12` means the first 12 bits match: the first octet `172` and the first four bits of the second octet. That is why the second octet must be from 16 to 31. `100.64.0.0/10` works the same way and covers `100.64` to `100.127`.

## Where each range comes from

RFC 1918 defines the three private ranges. RFC 1122 keeps `127.0.0.0/8` for loopback, and RFC 3927 keeps `169.254.0.0/16` for link-local addresses. RFC 5737 keeps the three documentation ranges, RFC 6598 the shared range, and RFC 5771 lists the multicast range `224.0.0.0/4`.

## Why ipcalc is only a helper

`ipcalc` 0.51 marks private, loopback (`Loopback`), link-local (`APIPA`) and multicast addresses on its last line. It does not know the documentation or shared ranges, so it prints only a class for them. The table of first octets covers every kind in the lab.

## What the checks compare

When the lab starts, it writes the list and a hidden answer key that only the administrator can read. Each check reads your `classes.txt` and looks for the line of every address of its kinds. A check passes when each of those lines exists and names the right kind. Upper and lower case in the kind do not matter.
