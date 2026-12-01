# Summary

An IPv4 address is a 32-bit number that names one interface. People write it in dotted decimal: four octets of 8 bits, each a number from 0 to 255, separated by dots. Each bit of an octet has a value from 128 down to 1, and the octet is the sum of the bits that are 1. `ipcalc` prints an address in decimal and binary, and `ipcalc -b` leaves out the binary columns. The number after the slash, such as `/24`, is the prefix length; it is not part of the address.

Some ranges have a special meaning. Private addresses from RFC 1918 work inside a network but are not forwarded on the internet. Loopback addresses stay inside the host, and link-local addresses stay on one link. The documentation ranges of RFC 5737 appear only in examples. The shared range is for internet providers, and multicast addresses name a group of hosts. Every other address is public.

Address classes A, B, C and D are history. The prefix length decides the size of a network today, but `ipcalc` still prints the class.

Key facts to remember:

- Private: `10.0.0.0/8`, `172.16.0.0/12` (to `172.31.255.255`), `192.168.0.0/16`.
- Loopback: `127.0.0.0/8`. Link-local: `169.254.0.0/16`.
- Documentation: `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`.
- Shared: `100.64.0.0/10`. Multicast: `224.0.0.0/4`.

<!-- astrona:playground:destroy -->
