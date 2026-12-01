#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-155-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/repair-155-010-03-01
# Remember the default route of the VM once, in a file that only root can
# read, so the checks know the right gateway and interface even when setup
# runs again after the route is gone.
key=/var/lib/astrona-lab/route.txt
if ! sudo test -s "$key"; then
  ip -j route show default |
    python3 -c 'import json, sys; route = json.load(sys.stdin)[0]; print(route["gateway"], route["dev"])' |
    root_file "$key" 0600
fi
read -r gateway device < <(sudo cat "$key")
# Break the host: remove every default route and switch IPv6 off on the
# loopback interface. The SSH connection of the learner comes in from the
# gateway address, which is on the local subnet, so it keeps working.
while ip route show default | grep -q .; do
  sudo ip route del default
done
sudo sysctl -q -w net.ipv6.conf.lo.disable_ipv6=1
new_workspace "$workspace"
printf 'gateway=%s\n' "$gateway" | student_file "$workspace/network.txt"
# Fail the start when the host is not broken as the task describes.
[[ -n "$device" ]]
! ip route show default | grep -q .
! ip -6 addr show dev lo | grep -q '::1'
