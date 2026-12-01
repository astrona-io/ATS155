#!/usr/bin/env bash
# Checks that the example state is in place. Grades nothing.
set -euo pipefail
command -v ipcalc >/dev/null
ip -br addr show lab0 | grep -q 192.168.155.10/24
