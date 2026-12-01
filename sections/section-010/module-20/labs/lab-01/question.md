# Plan An Office Subnet

The network team of the `harbor` office knows one host address of the office network, with its prefix length. It is in `office.txt` in your work folder `~/plan-155-010-02-01`, on the line `office-host=`.

Write `subnet.txt` in the same folder with these `key=value` lines, and configure the office interface `office0`:

1. `network=` and `broadcast=`: the network address and the broadcast address of the office network.
2. `first=`, `last=` and `hosts=`: the first and last usable host address and the number of usable hosts.
3. Give `office0` the first usable host address with the prefix length of the office network.
4. `subnet4=`: the office network is split into four equal subnets; write the fourth one in CIDR notation.

You are done when `astrona submit --watch` shows every check passing. Do not change `office.txt`.
