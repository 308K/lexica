# Changelog

All notable changes to this package are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/) and this project adheres to
[Semantic Versioning](https://semver.org/).

## [0.1.0] - 2026-07-09

### Added
- Initial release.
- `sort(arr, locale, strength, numeric, case-first, reverse)` — locale-aware
  Unicode collation of string arrays, backed by ICU4X (`icu_collator`) compiled
  to WebAssembly.
- `sort-auto(arr, ..options)` — auto-detects the locale from `text.lang` /
  `text.region` inside a `context`.
- Full CLDR collation data embedded in the wasm module (any BCP-47 locale works
  out of the box).
