#!/bin/sh
# Explicit operator step only. Never invoked by a build or test command.
# A stopped cluster and an explicitly running protected jitml profile are required.
# Normal mode owns a fresh 2-CPU/4-GiB/20+20-GiB throwaway jitml-probe VM;
# --helper-only validates one bounded helper in the protected profile first.
# Every image pull is an explicit preparation step. Helpers use cached immutable
# image identities, verified configured limits before start, and kernel limits
# before data work. Raw receipts and all command streams remain under .build/.
set -eu
exec python3 "$(dirname "$0")/vm-lifecycle-probe.py" "$@"
