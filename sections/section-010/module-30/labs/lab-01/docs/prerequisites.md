# Prerequisites

Use astrona and a terminal. Every command runs in a shell on the lab VM (virtual machine), not on your own computer.

Open a shell on the lab VM and move into the lab folder:

```sh
astrona ssh astro-ats-155-lab-010-03-01
cd ~/repair-155-010-03-01
```

You are logged in as the `student` user, who can use `sudo`. The VM runs Ubuntu 24.04 with iproute2 and `ping`. The editor `nano` is installed. The VM starts without a default route; your terminal keeps working, because its connection comes from the local subnet.
