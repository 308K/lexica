#!/usr/bin/env bash
# Compile every tests/*.typ file. A successful compile means all in-file
# `#assert.eq` checks passed. Run from anywhere.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT

fail=0
for f in "$root"/tests/*.typ; do
  name="$(basename "$f")"
  if typst compile --root "$root" "$f" "$out/${name%.typ}.pdf" >/dev/null 2>&1; then
    echo "PASS  $name"
  else
    echo "FAIL  $name"
    typst compile --root "$root" "$f" "$out/${name%.typ}.pdf" || true
    fail=1
  fi
done

exit $fail
