// lexica — locale-aware string array sorting for Typst.
//
// Backed by ICU4X (`icu_collator`) compiled to WebAssembly. See README.md.

#let _plugin = plugin("lexica.wasm")

// Map a Typst option to the value the wasm core expects: `auto` becomes `none`
// (CBOR null → "use the locale default" on the Rust side).
#let _norm(value) = if value == auto { none } else { value }

/// Sort an array of strings using locale-aware Unicode collation.
///
/// This is a pure function: it returns the sorted array directly.
///
/// - arr (array): the strings to sort.
/// - locale (str): a BCP-47 locale such as "zh-Hans", "en-US", "ja-JP",
///   "de-DE". Defaults to "en".
/// - strength (auto, str): comparison strength — one of "primary",
///   "secondary", "tertiary", "quaternary", "identical". `auto` uses the
///   locale default (typically "tertiary").
/// - numeric (bool): when true, embedded digit runs sort by numeric value
///   ("item2" before "item10").
/// - case-first (auto, str): "upper", "lower", or "false". `auto` uses the
///   locale default.
/// - reverse (bool): reverse the final order.
/// -> array
#let sort(
  arr,
  locale: "en",
  strength: auto,
  numeric: false,
  case-first: auto,
  reverse: false,
) = {
  assert(type(arr) == array, message: "lexica.sort: expected an array, got " + str(type(arr)))
  assert(type(locale) == str, message: "lexica.sort: `locale` must be a string")
  for item in arr {
    assert(type(item) == str, message: "lexica.sort: every element must be a string")
  }

  let config = (
    locale: locale,
    strength: _norm(strength),
    numeric: numeric,
    caseFirst: _norm(case-first),
    reverse: reverse,
  )

  cbor(_plugin.sort(cbor.encode(config), cbor.encode(arr)))
}

/// Auto-detecting variant of `sort`.
///
/// Reads the document's language via `text.lang` (and `text.region` when set)
/// to build the locale. Because it relies on `context`, this returns *content*,
/// not a reusable array value — use it where you display the result. For a
/// value you can keep computing with, call `sort` with an explicit `locale`.
///
/// Accepts the same named options as `sort` (except `locale`).
#let sort-auto(arr, ..options) = context {
  let loc = text.lang
  if text.region != none {
    loc = loc + "-" + text.region
  }
  sort(arr, locale: loc, ..options)
}
