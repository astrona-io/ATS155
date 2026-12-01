#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-155-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/repair-155-010-03-01
# Find the interface that reaches the gateway, as the learner does with
# ip route get, then repair both settings and write the report.
gateway="$(sudo sed -n 's/^gateway=//p' "$workspace/network.txt")"
device="$(ip route get "$gateway" | awk '{for (i = 1; i < NF; i++) if ($i == "dev") {print $(i + 1); exit}}')"
sudo ip route add default via "$gateway" dev "$device"
sudo sysctl -q -w net.ipv6.conf.lo.disable_ipv6=0
linklocal="$(ip -6 -br addr show dev "$device" scope link | awk '{print $3}')"
printf 'linklocal=%s\n' "$linklocal" | student_file "$workspace/report.txt"
