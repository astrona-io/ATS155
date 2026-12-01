# Classify IPv4 Addresses — Solution

You solve this lab by reading the first octets of each address, with `ipcalc` to check the ones you are not sure of. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check passes as you finish its task.

The list is different in every attempt. This walkthrough uses the list below; classify the addresses in your own file.

## Step 1: look at the starting state

Move into the work folder and print the list:

```sh
cd ~/classify-155-010-01-01
cat addresses.txt
```

```text
203.0.113.118
100.97.79.36
225.169.51.122
10.37.211.41
172.16.143.2
127.69.5.100
198.51.100.12
169.254.243.45
192.168.169.44
```

Compare the first octets of each address with this table:

| First octets | Kind |
| --- | --- |
| `127` | loopback |
| `10`, `172.16` to `172.31`, `192.168` | private |
| `169.254` | link-local |
| `192.0.2`, `198.51.100`, `203.0.113` | documentation |
| `100.64` to `100.127` | shared |
| `224` to `239` | multicast |

## Step 2: find the private addresses (check `private`)

`10.37.211.41` starts with `10`, and `192.168.169.44` starts with `192.168`. `172.16.143.2` has `16` as its second octet, which is inside `172.16` to `172.31`. When you are not sure, ask `ipcalc` with the prefix of the private range:

```sh
ipcalc -b 172.16.143.2/12
```

```text
Address:   172.16.143.2
Netmask:   255.240.0.0 = 12
Wildcard:  0.15.255.255
=>
Network:   172.16.0.0/12
HostMin:   172.16.0.1
HostMax:   172.31.255.254
Broadcast: 172.31.255.255
Hosts/Net: 1048574               Class B, Private Internet
```

`Private Internet` on the last line confirms it.

## Step 3: find the loopback and link-local addresses (check `loopback-link-local`)

`127.69.5.100` starts with `127`, so it is a loopback address. Every address from `127.0.0.0` to `127.255.255.255` is loopback, not only `127.0.0.1`. `169.254.243.45` starts with `169.254`, so it is link-local.

## Step 4: find the documentation addresses (check `documentation`)

`203.0.113.118` is in `203.0.113.0/24`, and `198.51.100.12` is in `198.51.100.0/24`. Both are documentation addresses. `ipcalc` 0.51 does not mark this range, so use the table.

## Step 5: find the shared and multicast addresses (check `shared-multicast`)

`100.97.79.36` has `97` as its second octet, inside `100.64` to `100.127`, so it is shared. `225.169.51.122` starts with `225`, inside `224` to `239`, so it is multicast.

## Step 6: write the answer file

Open `classes.txt` in `nano` with `nano classes.txt` and add one line for each address, with your own addresses:

```text
203.0.113.118=documentation
100.97.79.36=shared
225.169.51.122=multicast
10.37.211.41=private
172.16.143.2=private
127.69.5.100=loopback
198.51.100.12=documentation
169.254.243.45=link-local
192.168.169.44=private
```

Save with Ctrl+O and Enter, and leave `nano` with Ctrl+X. Print the file to check it:

```sh
cat classes.txt
```

To start again, delete the file with `rm classes.txt`.

## Step 7: submit

When `astrona submit --watch` shows every check passing, stop it with Ctrl+C and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

## Common pitfalls

> [!WARNING]
> - `172.32.0.0` and above are not private. The private range ends at `172.31.255.255`.
> - Every `127` address is loopback, and every `100.64` to `100.127` address is shared, not only the first one.
> - Write the kinds exactly as the task lists them, such as `link-local` with a hyphen.
