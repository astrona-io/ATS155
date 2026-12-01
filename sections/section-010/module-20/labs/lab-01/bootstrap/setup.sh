#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-155-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/plan-155-010-02-01
ensure_commands ipcalc
# One host address of the office network, new in every attempt: a private
# address with a prefix from /20 to /28. 10.0.0.0/16 is left out, so the
# office network never overlaps the network of the VM's own network card.
# The answer key stays in a file that only root can read.
prefix=$((20 + RANDOM % 9))
case $((RANDOM % 3)) in
  0) address="10.$((1 + RANDOM % 254)).$((RANDOM % 256)).$((1 + RANDOM % 254))" ;;
  1) address="172.$((16 + RANDOM % 16)).$((RANDOM % 256)).$((1 + RANDOM % 254))" ;;
  *) address="192.168.$((RANDOM % 256)).$((1 + RANDOM % 254))" ;;
esac
echo "$address/$prefix" | root_file /var/lib/astrona-lab/office.txt 0600
# The office interface: a dummy interface, joined to no network, switched on
# and with no IPv4 address.
sudo ip link del office0 2>/dev/null || true
sudo ip link add office0 type dummy
sudo ip link set office0 up
new_workspace "$workspace"
printf 'office-host=%s\n' "$address/$prefix" | student_file "$workspace/office.txt"
# Fail the start when the request or the interface is missing.
sudo grep -q '^office-host=' "$workspace/office.txt"
ip -br link show office0 | grep -q UP
command -v ipcalc >/dev/null
