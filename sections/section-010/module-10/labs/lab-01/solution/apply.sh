#!/usr/bin/env bash
# The reference solution. Runs inside the lab VM from /opt/astrona-lab, as
# the astrona user; every command the learner types runs as student.
set -euo pipefail
lab="ats-155-lab-010-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/classify-155-010-01-01
# Classify each address by its first octets, in the order of the table on
# the course page.
classify() {
  case "$1" in
    127.*) echo loopback ;;
    10.* | 192.168.* | 172.1[6-9].* | 172.2[0-9].* | 172.3[01].*) echo private ;;
    169.254.*) echo link-local ;;
    192.0.2.* | 198.51.100.* | 203.0.113.*) echo documentation ;;
    100.6[4-9].* | 100.[7-9][0-9].* | 100.1[01][0-9].* | 100.12[0-7].*) echo shared ;;
    22[4-9].* | 23[0-9].*) echo multicast ;;
    *) echo public ;;
  esac
}
while read -r address; do
  echo "$address=$(classify "$address")"
done < <(sudo cat "$workspace/addresses.txt") | student_file "$workspace/classes.txt"
