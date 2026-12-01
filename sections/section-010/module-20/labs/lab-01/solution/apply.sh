#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-155-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/plan-155-010-02-01
# Read the office address and let ipcalc work out the subnet, as the learner
# does; the split to two more network bits gives the fourth subnet.
host="$(sudo sed -n 's/^office-host=//p' "$workspace/office.txt")"
prefix="${host#*/}"
field() { ipcalc -b "$1" | awk -v key="$2:" '$1 == key {print $2}'; }
network="$(field "$host" Network)"
first="$(field "$host" HostMin)"
cat <<ANSWERS | student_file "$workspace/subnet.txt"
network=$network
broadcast=$(field "$host" Broadcast)
first=$first
last=$(field "$host" HostMax)
hosts=$(field "$host" Hosts/Net)
subnet4=$(ipcalc -b "$network" "/$((prefix + 2))" | awk '$1 == "Network:" {print $2}' | sed -n 5p)
ANSWERS
sudo ip addr flush dev office0
sudo ip addr add "$first/$prefix" dev office0
