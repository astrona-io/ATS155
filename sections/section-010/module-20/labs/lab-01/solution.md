# Plan An Office Subnet — Solution

You solve this lab with `ipcalc`, which prints every value the task asks for, and one `sudo ip addr add` command. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The office address is different in every attempt. This walkthrough uses `172.20.37.140/22`; use the address in your own file.

## Step 1: look at the starting state

Move into the work folder and print the request:

```sh
cd ~/plan-155-010-02-01
cat office.txt
```

```text
office-host=172.20.37.140/22
```

Check that `office0` has no IPv4 address yet. This command prints nothing:

```sh
ip -4 -br addr show office0
```

## Step 2: find the network and broadcast address (check `network-and-broadcast`)

Give `ipcalc` the address with its prefix length:

```sh
ipcalc -b 172.20.37.140/22
```

```text
Address:   172.20.37.140
Netmask:   255.255.252.0 = 22
Wildcard:  0.0.3.255
=>
Network:   172.20.36.0/22
HostMin:   172.20.36.1
HostMax:   172.20.39.254
Broadcast: 172.20.39.255
Hosts/Net: 1022                  Class B, Private Internet
```

The network address is on the `Network:` line and the broadcast address on the `Broadcast:` line. Open `subnet.txt` in `nano` with `nano subnet.txt` and add them, with your own values:

```text
network=172.20.36.0/22
broadcast=172.20.39.255
```

The prefix length after the network address is optional.

## Step 3: write the host range (check `host-range`)

`HostMin:` is the first usable host and `HostMax:` the last one. `Hosts/Net:` is the number of usable hosts. Add three more lines:

```text
first=172.20.36.1
last=172.20.39.254
hosts=1022
```

Save with Ctrl+O and Enter, and leave `nano` with Ctrl+X.

## Step 4: configure office0 (check `interface-address`)

Add the first usable host address to `office0`, with the prefix length of the office network:

```sh
sudo ip addr add 172.20.36.1/22 dev office0
```

The command prints nothing when it works. Check the address:

```sh
ip -4 -br addr show office0
```

```text
office0          UNKNOWN        172.20.36.1/22
```

If you typed a wrong address, delete it with `sudo ip addr del` and the same address and prefix, then add the right one.

## Step 5: find the fourth subnet (check `split`)

Four equal subnets need 2 more network bits, so the new prefix is 22 + 2 = 24. Give `ipcalc` the network and the new prefix:

```sh
ipcalc -b 172.20.36.0/22 /24
```

The output is long; these are the lines of the four subnets, shortened:

```text
 1.
Network:   172.20.36.0/24
 2.
Network:   172.20.37.0/24
 3.
Network:   172.20.38.0/24
 4.
Network:   172.20.39.0/24
```

Add the fourth one to `subnet.txt`:

```text
subnet4=172.20.39.0/24
```

## Step 6: check the answer file

Print the file:

```sh
cat subnet.txt
```

```text
network=172.20.36.0/22
broadcast=172.20.39.255
first=172.20.36.1
last=172.20.39.254
hosts=1022
subnet4=172.20.39.0/24
```

## Step 7: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> - Use the prefix length from `office.txt` everywhere, also on `office0`. `172.20.36.1/24` is not the same as `172.20.36.1/22`.
> - `first=` is one above the network address, not the network address itself.
> - Split the office network, not the host address: give `ipcalc` the network address and the new prefix.
