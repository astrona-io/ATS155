#!/usr/bin/env bash
# Runs inside the lab VM from /opt/astrona-lab, as the astrona user.
# Builds the starting state of the lab.
set -euo pipefail
lab="ats-155-lab-010-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM %s\n' "$lab" >&2
  exit 1
fi
lab_directory="$(cd "$(dirname "$0")/.." && pwd)"
source "$lab_directory/bootstrap/helpers.sh"
workspace=/home/student/classify-155-010-01-01
ensure_commands ipcalc
# Nine addresses, new in every attempt: three private (one from each RFC 1918
# range), one loopback, one link-local, two documentation, one shared and one
# multicast. The answer key stays in a file that only root can read.
octet() { echo $((1 + RANDOM % 254)); }
documentation_ranges=(192.0.2 198.51.100 203.0.113)
first=$((RANDOM % 3))
second=$(((first + 1 + RANDOM % 2) % 3))
{
  echo "10.$((RANDOM % 256)).$((RANDOM % 256)).$(octet) private"
  echo "172.$((16 + RANDOM % 16)).$((RANDOM % 256)).$(octet) private"
  echo "192.168.$((RANDOM % 256)).$(octet) private"
  echo "127.$((RANDOM % 256)).$((RANDOM % 256)).$(octet) loopback"
  echo "169.254.$(octet).$(octet) link-local"
  echo "${documentation_ranges[$first]}.$(octet) documentation"
  echo "${documentation_ranges[$second]}.$(octet) documentation"
  echo "100.$((64 + RANDOM % 64)).$((RANDOM % 256)).$(octet) shared"
  echo "$((224 + RANDOM % 16)).$((RANDOM % 256)).$((RANDOM % 256)).$(octet) multicast"
} | shuf | root_file /var/lib/astrona-lab/addresses.txt 0600
new_workspace "$workspace"
sudo awk '{print $1}' /var/lib/astrona-lab/addresses.txt | student_file "$workspace/addresses.txt"
# Fail the start when the list is not complete.
[[ "$(sudo cat "$workspace/addresses.txt" | wc -l)" -eq 9 ]]
command -v ipcalc >/dev/null
