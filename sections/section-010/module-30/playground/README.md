# Gateways And IPv6 Playground

Author README for the ungraded playground. The guide is in `docs/overview.md`.

The playground runs one QEMU VM from the `24.04-cks` image of
[qcow2-base-image](https://github.com/astrona-io/qcow2-base-image). The image
reference is set once, in `config.yaml`. `bootstrap/setup.sh` runs inside the
VM as the `astrona` user; the helper functions of
`scripts/ci/lab-files/vm-helpers.sh` are inlined, because astrona copies only
this file into the VM.

The setup installs `ipcalc` 0.51 from the Ubuntu archive with the pinned
version of `ensure_commands`, and adds the dummy interface `lab0`
(`02:00:00:00:01:55`, `192.168.155.10/24`, switched on), so the outputs match
the module pages. It fails the start when either is missing. The interface
does not survive a reboot.

The learner logs in as `student` with `astrona ssh astro-ats-155-playground-010-03`.
`validate.sh` only checks the example state; the playground grades nothing.

Not run end to end yet: the outputs on the pages were captured with the same
tool versions in an Ubuntu 24.04 container, in a network namespace built like
the VM.
