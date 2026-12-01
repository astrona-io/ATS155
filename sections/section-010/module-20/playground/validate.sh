#!/usr/bin/env bash
# Checks that the example state is in place. Grades nothing.
set -euo pipefail
command -v ipcalc >/dev/null
ip -br link show lab1 | grep -q UP
