//! WASM core for the `lexica` Typst package.
//!
//! Exposes a single `sort` function to Typst through the
//! [`wasm-minimal-protocol`](https://github.com/typst-community/wasm-minimal-protocol).
//! Data crosses the FFI boundary as CBOR: Typst sends a config map and the input
//! array (via `cbor.encode`), and receives the sorted array back (via `cbor`).
//!
//! The actual sorting lives in the pure [`sort_impl`] function so it can be unit
//! tested on the host target with a plain `cargo test` (no wasm runtime needed).

use icu::collator::options::{CollatorOptions, Strength};
use icu::collator::preferences::{CollationCaseFirst, CollationNumericOrdering};
use icu::collator::{Collator, CollatorPreferences};
use icu::locale::Locale;
use serde::Deserialize;

/// Sorting configuration decoded from the Typst side.
///
/// `strength` and `case_first` are `None` when Typst passes `auto`/`none`,
/// meaning "use the locale's default".
#[derive(Debug, Deserialize)]
pub struct Config {
    /// BCP-47 locale, e.g. `"zh-Hans"`, `"en-US"`, `"ja-JP"`.
    pub locale: String,
    /// `"primary" | "secondary" | "tertiary" | "quaternary" | "identical"`.
    #[serde(default)]
    pub strength: Option<String>,
    /// Natural ordering of embedded digit runs (`item2` < `item10`).
    #[serde(default)]
    pub numeric: bool,
    /// `"upper" | "lower" | "false"`; controls case ordering.
    #[serde(default, rename = "caseFirst")]
    pub case_first: Option<String>,
    /// Reverse the final order.
    #[serde(default)]
    pub reverse: bool,
}

/// Sort `items` according to `cfg`. Pure and host-testable.
pub fn sort_impl(cfg: &Config, mut items: Vec<String>) -> Result<Vec<String>, String> {
    let locale: Locale = cfg
        .locale
        .parse()
        .map_err(|e| format!("lexica: invalid locale '{}': {e}", cfg.locale))?;

    let mut prefs = CollatorPreferences::from(&locale);

    if cfg.numeric {
        prefs.numeric_ordering = Some(CollationNumericOrdering::True);
    }

    match cfg.case_first.as_deref() {
        None => {}
        Some("upper") => prefs.case_first = Some(CollationCaseFirst::Upper),
        Some("lower") => prefs.case_first = Some(CollationCaseFirst::Lower),
        Some("false") | Some("none") => prefs.case_first = Some(CollationCaseFirst::False),
        Some(other) => {
            return Err(format!(
                "lexica: invalid case-first '{other}' (expected upper/lower/false)"
            ))
        }
    }

    let mut options = CollatorOptions::default();
    if let Some(s) = cfg.strength.as_deref() {
        options.strength = Some(match s {
            "primary" => Strength::Primary,
            "secondary" => Strength::Secondary,
            "tertiary" => Strength::Tertiary,
            "quaternary" => Strength::Quaternary,
            "identical" => Strength::Identical,
            other => {
                return Err(format!(
                    "lexica: invalid strength '{other}' (expected primary/secondary/tertiary/quaternary/identical)"
                ))
            }
        });
    }

    let collator = Collator::try_new(prefs, options)
        .map_err(|e| format!("lexica: could not build collator for '{}': {e}", cfg.locale))?;

    items.sort_by(|a, b| collator.compare(a, b));
    if cfg.reverse {
        items.reverse();
    }
    Ok(items)
}

// ---------------------------------------------------------------------------
// FFI layer (wasm target only) — thin CBOR wrapper around `sort_impl`.
// ---------------------------------------------------------------------------
#[cfg(target_arch = "wasm32")]
mod ffi {
    use super::{sort_impl, Config};
    use wasm_minimal_protocol::*;

    initiate_protocol!();

    /// Typst entry point. `config` and `data` are CBOR byte buffers.
    /// Returns the CBOR-encoded sorted array, or an error string.
    #[wasm_func]
    pub fn sort(config: &[u8], data: &[u8]) -> Result<Vec<u8>, String> {
        let cfg: Config =
            ciborium::from_reader(config).map_err(|e| format!("lexica: bad config: {e}"))?;
        let items: Vec<String> =
            ciborium::from_reader(data).map_err(|e| format!("lexica: bad input array: {e}"))?;
        let sorted = sort_impl(&cfg, items)?;
        let mut out = Vec::new();
        ciborium::into_writer(&sorted, &mut out)
            .map_err(|e| format!("lexica: encode failed: {e}"))?;
        Ok(out)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn v(items: &[&str]) -> Vec<String> {
        items.iter().map(|s| s.to_string()).collect()
    }

    fn cfg(locale: &str) -> Config {
        Config {
            locale: locale.into(),
            strength: None,
            numeric: false,
            case_first: None,
            reverse: false,
        }
    }

    #[test]
    fn english_basic() {
        let out = sort_impl(&cfg("en-US"), v(&["banana", "apple", "cherry"])).unwrap();
        assert_eq!(out, v(&["apple", "banana", "cherry"]));
    }

    #[test]
    fn german_umlaut() {
        // In German, 'ä' sorts right after 'a', before 'z'.
        let out = sort_impl(&cfg("de-DE"), v(&["z", "ä", "a"])).unwrap();
        assert_eq!(out, v(&["a", "ä", "z"]));
    }

    #[test]
    fn chinese_pinyin() {
        // Pinyin order: 安(ān) < 北(běi) < 中(zhōng).
        let out = sort_impl(&cfg("zh-Hans"), v(&["中", "北", "安"])).unwrap();
        assert_eq!(out, v(&["安", "北", "中"]));
    }

    #[test]
    fn japanese_kana() {
        // Kana order: あ < か < さ.
        let out = sort_impl(&cfg("ja-JP"), v(&["さ", "あ", "か"])).unwrap();
        assert_eq!(out, v(&["あ", "か", "さ"]));
    }

    #[test]
    fn numeric_ordering() {
        let mut c = cfg("en-US");
        c.numeric = true;
        let out = sort_impl(&c, v(&["item10", "item2", "item1"])).unwrap();
        assert_eq!(out, v(&["item1", "item2", "item10"]));
    }

    #[test]
    fn reverse_order() {
        let mut c = cfg("en-US");
        c.reverse = true;
        let out = sort_impl(&c, v(&["apple", "banana", "cherry"])).unwrap();
        assert_eq!(out, v(&["cherry", "banana", "apple"]));
    }

    #[test]
    fn edge_cases() {
        assert_eq!(sort_impl(&cfg("en-US"), v(&[])).unwrap(), v(&[]));
        assert_eq!(sort_impl(&cfg("en-US"), v(&["solo"])).unwrap(), v(&["solo"]));
    }

    #[test]
    fn korean_hangul() {
        // Hangul syllable order: 가 < 나 < 다 < 라.
        let out = sort_impl(&cfg("ko"), v(&["다", "가", "라", "나"])).unwrap();
        assert_eq!(out, v(&["가", "나", "다", "라"]));
    }

    #[test]
    fn french_accents() {
        // In French, accented base letters keep their alphabetical position.
        let out = sort_impl(&cfg("fr"), v(&["côte", "coté", "cote", "côté"])).unwrap();
        assert_eq!(out, v(&["cote", "coté", "côte", "côté"]));
    }

    #[test]
    fn german_phonebook() {
        // Phonebook order expands ä → ae, so Schäfer sits after Schmidt.
        let out = sort_impl(
            &cfg("de-u-co-phonebk"),
            v(&["Schmidt", "Schäfer", "Schulz"]),
        )
        .unwrap();
        assert_eq!(out, v(&["Schäfer", "Schmidt", "Schulz"]));
    }

    #[test]
    fn chinese_stroke() {
        // Stroke (= radical-stroke) order: 一 二 三 中 北 安.
        let out = sort_impl(&cfg("zh-Hans-u-co-stroke"), v(&["中", "北", "安", "一", "二", "三"])).unwrap();
        assert_eq!(out, v(&["一", "二", "三", "中", "北", "安"]));
    }

    #[test]
    fn chinese_zhuyin() {
        // Bopomofo order: 北(b) 中(zh) 安(a-vowel).
        let out = sort_impl(&cfg("zh-Hans-u-co-zhuyin"), v(&["中", "北", "安"])).unwrap();
        assert_eq!(out, v(&["北", "中", "安"]));
    }

    #[test]
    fn invalid_locale_errors() {
        assert!(sort_impl(&cfg("not a locale!!"), v(&["a"])).is_err());
    }
}
