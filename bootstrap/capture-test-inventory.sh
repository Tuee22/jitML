#!/bin/sh
# Run inside the admitted Linux CPU project container, with the cluster stopped.
# This lists tests; it does not execute them or issue a passing test record.
set -eu

if [ ! -f /.dockerenv ]; then
  printf '%s\n' 'inventory capture requires the Linux CPU project container' >&2
  exit 1
fi
candidate=.build/runtime/validation/observed-linux-cpu-inventory.json
rm -f "$candidate"
trap 'status=$?; if [ "$status" -ne 0 ]; then rm -f "$candidate"; fi' 0

if [ -z "${TMPDIR:-}" ] || [ ! -d "$TMPDIR" ]; then
  printf '%s\n' 'inventory capture requires an existing bounded disk TMPDIR' >&2
  exit 1
fi
if env | awk -F= '/^TASTY_[^=]*=./ { found = 1 } END { exit !found }'; then
  printf '%s\n' 'inventory capture refuses ambient TASTY_ variables' >&2
  exit 1
fi

export JITML_SUBSTRATE=linux-cpu
unset JITML_INVENTORY_TEST_IDENTITY
root=.build/runtime/inventory-capture
mkdir -p "$root" .build/runtime/validation
capture_dir=$(mktemp -d "$root/attempt.XXXXXXXX")

# The library must already be built, so the production digest reader is available.
cabal exec -v0 -- runghc -package=jitml bootstrap/test-inventory.hs stamp > "$capture_dir/source-before"
cabal build -j1 \
  test:jitml-unit test:jitml-integration test:jitml-sl-canonicals \
  test:jitml-rl-canonicals test:jitml-hyperparameter test:jitml-backends \
  test:jitml-daemon-lifecycle test:jitml-e2e test:jitml-negative-controls \
  test:jitml-model-convergence

for gate in jitml-unit jitml-integration jitml-sl-canonicals jitml-rl-canonicals \
  jitml-hyperparameter jitml-backends jitml-daemon-lifecycle jitml-e2e \
  jitml-negative-controls jitml-model-convergence; do
  binary=$(cabal list-bin "test:$gate")
  sha256sum "$binary" | awk '{print $1}' > "$capture_dir/$gate.sha256"
  "$binary" --list-tests > "$capture_dir/$gate.cases"
  sha256sum "$binary" | awk '{print $1}' > "$capture_dir/$gate.after.sha256"
  cmp "$capture_dir/$gate.sha256" "$capture_dir/$gate.after.sha256"
done

cabal exec -v0 -- runghc -package=jitml bootstrap/test-inventory.hs stamp > "$capture_dir/source-after"
cmp "$capture_dir/source-before" "$capture_dir/source-after"
source_sha=$(cat "$capture_dir/source-after")
cabal exec -v0 -- runghc -package=jitml bootstrap/test-inventory.hs write "$capture_dir" "$source_sha"
cabal exec -v0 -- runghc -package=jitml bootstrap/test-inventory.hs stamp > "$capture_dir/source-final"
cmp "$capture_dir/source-before" "$capture_dir/source-final"
