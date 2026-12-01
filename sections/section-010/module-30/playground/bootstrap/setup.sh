#!/usr/bin/env bash
# Runs inside the playground VM as the astrona user (Gateways And IPv6). astrona copies
# only this file into the VM, so the helper functions are inlined below.
set -euo pipefail
getent passwd student >/dev/null || { printf 'The VM has no student user\n' >&2; exit 1; }

# Helper functions from scripts/ci/lab-files/vm-helpers.sh.
student_home=/home/student

# The Ubuntu 24.04 packages a lab may install, pinned to the version in the
# noble release pocket, which never changes. The Ubuntu cloud image already
# ships iproute2, ping, tracepath, curl, dig, nc, nft, ufw and tcpdump, so
# only these are installed, and only when the command is missing. apt checks
# them against the signed package lists of the Ubuntu archive.
declare -A pinned_packages=(
  [ipcalc]="ipcalc=0.51-1"
  [traceroute]="traceroute=1:2.1.5-1"
  [nginx]="nginx=1.24.0-2ubuntu7 nginx-common=1.24.0-2ubuntu7"
)

# Run a command as student, with student's HOME.
as_student() {
  sudo -u student -H "$@"
}

# Write standard input to a file that student owns, creating its folders:
# student_file <path> [mode]
student_file() {
  local path="$1" mode="${2:-0644}"
  as_student mkdir -p "$(dirname "$path")"
  as_student tee "$path" >/dev/null
  as_student chmod "$mode" "$path"
}

# Write standard input to a file that root owns: root_file <path> [mode]
root_file() {
  local path="$1" mode="${2:-0644}"
  sudo mkdir -p "$(dirname "$path")"
  sudo tee "$path" >/dev/null
  sudo chmod "$mode" "$path"
}

# Install pinned packages by the command they provide: ensure_commands <command>...
ensure_commands() {
  local name missing=()
  for name in "$@"; do
    if ! command -v "$name" >/dev/null 2>&1; then
      # shellcheck disable=SC2206  # a package list is space-separated
      missing+=(${pinned_packages[$name]})
    fi
  done
  [[ ${#missing[@]} -eq 0 ]] && return 0
  local attempt
  for attempt in 1 2 3; do
    if sudo DEBIAN_FRONTEND=noninteractive apt-get update -qq &&
      sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
        -o Dpkg::Options::=--force-confold "${missing[@]}" >/dev/null; then
      return 0
    fi
    sleep 10
  done
  printf 'Could not install %s\n' "${missing[*]}" >&2
  return 1
}

# --- The playground -------------------------------------------------------
# ipcalc 0.51 from the Ubuntu archive, and one practice interface (a dummy
# interface, joined to no network) with a fixed MAC address, so the outputs
# match the module pages: lab0 with 192.168.155.10/24, switched on.
ensure_commands ipcalc
sudo ip link del lab0 2>/dev/null || true
sudo ip link add lab0 type dummy
sudo ip link set lab0 address 02:00:00:00:01:55
sudo ip address add 192.168.155.10/24 dev lab0
sudo ip link set lab0 up
# Fail the start when the tools or the interface are not as the pages show.
command -v ipcalc >/dev/null
ip -br addr show lab0 | grep -q 192.168.155.10/24
