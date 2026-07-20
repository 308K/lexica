# lexica

Sort string arrays with locale-aware Unicode collation.

`lexica` sorts strings the way humans in a given language expect — pinyin order for Chinese, kana order for Japanese, umlauts next to their base letters in German, natural number ordering, and so on. It is powered by [ICU4X](https://github.com/unicode-org/icu4x) (`icu_collator`) compiled to WebAssembly, with the full CLDR collation data embedded, so **any BCP-47 locale works out of the box** — no data files to ship.

```typ
#import "@preview/lexica:0.1.0": sort

#sort(("banana", "apple", "cherry"), locale: "en-US")
// -> ("apple", "banana", "cherry")

#sort(("中文", "北京", "安徽"), locale: "zh")
// -> ("安徽", "北京", "中文")   (pinyin order)
```

## Why not the built-in `array.sorted`?

Typst's `array.sorted` compares strings by Unicode code point, which does not match human expectations: `"Z"` sorts before `"a"`, `"item10"` before `"item2"`, and accented or CJK characters land in surprising places. `lexica` uses proper locale collation instead.

## Installation

Once published, import directly:

```typ
#import "@preview/lexica:0.1.0": sort, sort-auto
```

To try it before publishing, install it as a local package (see [Building from source](#building-from-source)) and import via `@local/lexica`.

## API

### `sort(arr, locale: "en", strength: auto, numeric: false, case-first: auto, reverse: false)`

Returns a new array sorted according to `locale`. This is a **pure function** — it returns the sorted array directly, so you can keep computing with it.

| Argument     | Type          | Default | Description |
|--------------|---------------|---------|-------------|
| `arr`        | `array`       | —       | Array of strings to sort. |
| `locale`     | `str`         | `"en"`  | BCP-47 locale, e.g. `"zh"`, `"en-US"`, `"ja-JP"`, `"de-DE"`. |
| `strength`   | `auto`/`str`  | `auto`  | Comparison depth: `"primary"`, `"secondary"`, `"tertiary"`, `"quaternary"`, `"identical"`. `auto` = locale default. |
| `numeric`    | `bool`        | `false` | Sort embedded digit runs by value (`"item2"` before `"item10"`). |
| `case-first` | `auto`/`str`  | `auto`  | `"upper"`, `"lower"`, or `"false"`. |
| `reverse`    | `bool`        | `false` | Reverse the final order. |

```typ
#sort(("z", "ä", "a"), locale: "de-DE")            // ("a", "ä", "z")
#sort(("さ", "あ", "か"), locale: "ja-JP")          // ("あ", "か", "さ")
#sort(("item10", "item2"), locale: "en", numeric: true)  // ("item2", "item10")
#sort(("a", "b", "c"), locale: "en", reverse: true)      // ("c", "b", "a")
```

**Strength** controls how many levels are compared. `"primary"` ignores accents and case (`"resume"` = `"résumé"` = `"RESUME"`); `"secondary"` distinguishes accents but not case; `"tertiary"` (usual default) distinguishes case too.

**Alternate collations** are selected through the BCP-47 `-u-co-*` extension on `locale` — no extra arguments needed:

```typ
#sort(("中", "北", "安"), locale: "zh")             // Pinyin (default): 安 北 中
#sort(("中", "北", "安"), locale: "zh-u-co-stroke")  // Stroke Order:    中 北 安
#sort(("中", "北", "安"), locale: "zh-u-co-zhuyin") // Bopomofo:         北 中 安
#sort(("中", "北", "安"), locale: "zh-u-co-unihan") // Radical-Stroke:   中 北 安
#sort(("Schmidt","Schäfer","Schulz"), locale: "de-u-co-phonebk") // ä → ae
```

Common values: `stroke` (radical-stroke), `zhuyin` (bopomofo), `phonebk` (phonebook expansion of umlauts/accents), `pinyin`, `eor` (Korean), `dict`, `search`. Availability depends on what the embedded CLDR data covers.

### `sort-auto(arr, ..options)`

Like `sort`, but detects the locale from the document's language via `text.lang` (and `text.region` when set), inside a `context`.

```typ
#set text(lang: "de")
#sort-auto(("Zeder", "Äpfel", "Apfel"))
```

> **Note:** because it uses `context`, `sort-auto` returns *content*, not a reusable array value. Use it where you display the result. If you need the
> sorted array as a value for further computation, call `sort` with an explicit `locale` (e.g. `context sort(arr, locale: text.lang)`).

## Examples

See [`examples/example.typ`](examples/example.typ) for a full gallery.

![Example gallery](examples/example.png)

## Building from source

The wasm core is written in Rust (`rust/`) and compiled to `wasm32-unknown-unknown`.

```sh
rustup target add wasm32-unknown-unknown
./build.sh          # or ./build.ps1 on Windows
```

This produces `lexica.wasm` at the package root. To install locally:

```sh
# Linux:   ~/.local/share/typst/packages/local/lexica/0.1.0
# macOS:   ~/Library/Application Support/typst/packages/local/lexica/0.1.0
# Windows: %APPDATA%\typst\packages\local\lexica\0.1.0
```

Copy `typst.toml`, `lib.typ`, `lexica.wasm`, `README.md`, and `LICENSE` there, then `#import "@local/lexica:0.1.0": *`.

## Testing

```sh
cd rust && cargo test          # Rust unit tests (host target)
./tests/run.sh                 # Typst assertion tests (compile == pass)
```

## License

The Typst and Rust source code is licensed under the [MIT License](LICENSE). The compiled `lexica.wasm` embeds Unicode CLDR collation data, which is distributed
under the [Unicode License v3](https://www.unicode.org/license.txt). The overall SPDX expression for the package is therefore `MIT AND Unicode-3.0`.
