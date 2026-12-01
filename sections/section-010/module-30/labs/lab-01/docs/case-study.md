# Starting Environment

The lab VM runs Ubuntu 24.04. It has no default route, and IPv6 is switched off on the loopback interface `lo`, so `::1` is missing. The work folder `~/repair-155-010-03-01` holds `network.txt` with the address of the default gateway. There is no `report.txt` yet.

Your terminal keeps working without a default route, because its connection comes in from the gateway address on the local subnet. Repair the default route and the IPv6 loopback address, and report the link-local address of the interface that reaches the gateway.
