# Build the lexica wasm core and copy it to the package root (Windows/PowerShell).
#
# Requirements: rustup target add wasm32-unknown-unknown
# Optional (smaller binary): wasm-opt (from binaryen)
$ErrorActionPreference = "Stop"

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location (Join-Path $here "rust")

Write-Host ">> building lexica-wasm (release, wasm32-unknown-unknown)"
cargo build --release --target wasm32-unknown-unknown

$src = "target/wasm32-unknown-unknown/release/lexica_wasm.wasm"
$dst = Join-Path $here "lexica.wasm"
Copy-Item $src $dst -Force

# Optional size optimization.
if (Get-Command wasm-opt -ErrorAction SilentlyContinue) {
    Write-Host ">> optimizing with wasm-opt -Oz"
    wasm-opt -Oz $dst -o $dst
} else {
    Write-Host ">> wasm-opt not found (optional); skipping"
}

$size = (Get-Item $dst).Length
Write-Host (">> wrote {0} ({1} bytes, {2:N2} MiB)" -f $dst, $size, ($size / 1MB))
