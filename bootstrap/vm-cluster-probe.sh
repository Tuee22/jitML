#!/bin/sh
# Explicit operator step only; never called by a test or build command.
# Owns jitml-kind-probe, leaves jitml and the global Docker context intact.
# Raw receipts, command streams and image archives stay under ignored .build/.
set -eu
exec python3 "$(dirname "$0")/vm-cluster-probe.py" "$@"
