// Assertion-based tests for lexica.
// Run with: typst compile tests/basic.typ (a successful compile == passing).
#import "../lib.typ": sort, sort-auto

// English: case/accent-insensitive base ordering.
#assert.eq(
  sort(("banana", "apple", "cherry"), locale: "en-US"),
  ("apple", "banana", "cherry"),
)

// German: ä sorts right after a, before z.
#assert.eq(
  sort(("z", "ä", "a"), locale: "de-DE"),
  ("a", "ä", "z"),
)

// Chinese pinyin: 安(ān) < 北(běi) < 中(zhōng).
#assert.eq(
  sort(("中", "北", "安"), locale: "zh-Hans"),
  ("安", "北", "中"),
)

// Japanese kana: あ < か < さ.
#assert.eq(
  sort(("さ", "あ", "か"), locale: "ja-JP"),
  ("あ", "か", "さ"),
)

// Numeric ordering: item2 before item10.
#assert.eq(
  sort(("item10", "item2", "item1"), locale: "en", numeric: true),
  ("item1", "item2", "item10"),
)

// Reverse.
#assert.eq(
  sort(("apple", "banana", "cherry"), locale: "en", reverse: true),
  ("cherry", "banana", "apple"),
)

// Edge cases.
#assert.eq(sort((), locale: "en"), ())
#assert.eq(sort(("solo",), locale: "en"), ("solo",))

// Auto-detect returns content (compiles without error).
#set text(lang: "ja")
#sort-auto(("さ", "あ", "か"))

#set page(height: auto)
All lexica tests passed.
