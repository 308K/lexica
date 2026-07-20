#!/usr/bin/env bash
# Build the lexica wasm core and copy it to the package root.
#
# Requirements:
#   rustup target add wasm32-unknown-unknown
# Optional (smaller binary):
#   wasm-opt (from binaryen)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$here/rust"

echo ">> building lexica-wasm (release, wasm32-unknown-unknown)"
cargo build --release --target wasm32-unknown-unknown

src="target/wasm32-unknown-unknown/release/lexica_wasm.wasm"
dst="$here/lexica.wasm"
cp "$src" "$dst"

# The Typst runtime forbids arbitrary host imports. icu_collator needs none,
# but if a future dependency pulls in WASI, stub it out, e.g.:
#   cargo install wasi-stub && wasi-stub -o "$dst" "$dst"

# Optional size optimization.
if command -v wasm-opt >/dev/null 2>&1; then
  echo ">> optimizing with wasm-opt -Oz"
  wasm-opt -Oz "$dst" -o "$dst"
else
  echo ">> wasm-opt not found (optional); skipping"
fi

size=$(wc -c < "$dst")
echo ">> wrote $dst ($size bytes, $(awk "BEGIN{printf \"%.2f\", $size/1048576}") MiB)"
