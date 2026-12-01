# The Parts Of An IPv4 Address

An address such as `10.0.2.15` looks like four random numbers. It is really one 32-bit binary number, written in a form that people can read. Once you see the bits behind the numbers, it becomes clear why some addresses belong to the same network and others do not. This page shows you how to read an IPv4 address both ways.

## Read the addresses of your host

Start with a real address. `ip -4 -br addr` prints only the IPv4 addresses of each interface, one interface per line:

```sh
ip -4 -br addr
```

```text
lo               UNKNOWN        127.0.0.1/8
enp0s1           UP             10.0.2.15/24 metric 100
lab0             UNKNOWN        192.168.155.10/24
```

The network card of your playground can have another name, and the interfaces can appear in another order. The third column holds the IPv4 address of each interface, followed by a slash and a number such as `/24`. The number after the slash is the prefix length. It says how many bits at the start of the address name the network. The rest of this page is about the address itself.

## Four octets in dotted decimal

An IPv4 address is 32 bits long. A bit is a binary digit: 0 or 1. People do not read 32 bits easily, so the address is cut into four groups of 8 bits. A group of 8 bits is called an octet. Each octet is written as a decimal number from 0 to 255, and dots separate the four octets. This form is called dotted decimal.

![Diagram: the address 192.168.155.10 is 32 bits in four octets; each octet is 8 bits and one decimal number from 0 to 255](images/octets.svg)

The largest octet is `255`, because 8 bits can hold 256 values: 0 to 255. An address with a number above 255 is not valid. `256.1.1.1` and `192.168.155.300` are not IPv4 addresses.

## From decimal to binary

Each bit of an octet has a fixed value. From left to right the values are 128, 64, 32, 16, 8, 4, 2 and 1. An octet is the sum of the values of the bits that are 1.

| Bit value | 128 | 64 | 32 | 16 | 8 | 4 | 2 | 1 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `155` | 1 | 0 | 0 | 1 | 1 | 0 | 1 | 1 |
| `10` | 0 | 0 | 0 | 0 | 1 | 0 | 1 | 0 |

So `155` is 128 + 16 + 8 + 2 + 1, written as `10011011`. `10` is 8 + 2, written as `00001010`. To convert a decimal number, start at the left: if the number is at least 128, write 1 and subtract 128; otherwise write 0. Repeat with 64, 32 and the rest.

You do not have to do this by hand. `ipcalc` prints the address in binary next to the decimal form. Give it the address with its prefix length:

```sh
ipcalc 192.168.155.10/24
```

```text
Address:   192.168.155.10       11000000.10101000.10011011. 00001010
Netmask:   255.255.255.0 = 24   11111111.11111111.11111111. 00000000
Wildcard:  0.0.0.255            00000000.00000000.00000000. 11111111
=>
Network:   192.168.155.0/24     11000000.10101000.10011011. 00000000
HostMin:   192.168.155.1        11000000.10101000.10011011. 00000001
HostMax:   192.168.155.254      11000000.10101000.10011011. 11111110
Broadcast: 192.168.155.255      11000000.10101000.10011011. 11111111
Hosts/Net: 254                   Class C, Private Internet
```

The first line is the address: `192` is `11000000`, `168` is `10101000`, `155` is `10011011` and `10` is `00001010`. `ipcalc` puts a space where the network part of the address ends. The other lines describe the network that the address belongs to. On a terminal, `ipcalc` prints the lines in colour.

> [!NOTE]
> On Ubuntu, the package `ipcalc` is version 0.51. Fedora and RHEL ship a different program with the same name, with other options and another output format. It prints the same values, without the binary columns.

## Classes are history

The last line of the `ipcalc` output says `Class C`. Before 1993, the first bits of an address fixed the size of its network: class A, B or C. Classes no longer decide anything on a modern network, because the prefix length does that job. You still meet the words in older guides and in `ipcalc`, so it helps to know the first octets: class A is 0 to 127, class B is 128 to 191, class C is 192 to 223, and class D (224 to 239) is multicast.

You can now read an IPv4 address as four octets, convert an octet to binary, and use `ipcalc` to see the bits. The next step is to learn which address ranges have a special meaning.

## Common pitfalls

> [!WARNING]
> - An octet is never larger than 255. `ipcalc 192.168.155.300/24` prints `INVALID ADDRESS: 192.168.155.300`.
> - The `/24` after an address is the prefix length, not part of the address. Leave it out when a task asks for the address alone.
> - Without a prefix, `ipcalc` 0.51 assumes `/24` for every address. Always give the prefix length.
