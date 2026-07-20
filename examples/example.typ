// Example usage of lexica.
//
// After publishing, import it as:
//   #import "@preview/lexica:0.1.0": sort, sort-auto
// In this repository we import the local entrypoint directly:
#import "../lib.typ": sort, sort-auto

#set page(width: 17cm, height: auto, margin: 1cm)
#set text(font: ("Source Serif 4"), size: 12pt)
#show raw: set text(font: ("JetBrains Mono", "Sarasa Mono SC", "TH-Times"), size: 12pt)

= lexica — locale-aware sorting

== English (`en`)

#sort(("banana", "apple", "Cherry", "cherry"), locale: "en")

== German (`de`) — ä sorts next to a

#sort(("Zeder", "Äpfel", "Apfel", "Osten"), locale: "de")

== German Phonebook Order (de-u-co-phonebk) — ä → ae

#sort(("Schmidt", "Schäfer", "Schulz"), locale: "de-u-co-phonebk")

== French (`fr`) — accented letters keep their base order

#sort(("côte", "coté", "cote", "côté"), locale: "fr")

== Swedish (`sv`) — å, ä, ö sort at the end of the alphabet
#sort(("Zebra", "Älg", "Apel", "Ödla", "Åsna"), locale: "sv")

== Spanish (`es`) — ñ sorts after n
#sort(("nube", "ñandú", "nadar", "nutria"), locale: "es")

== Spanish traditional (`es-u-co-trad`) — ch and ll as single letters
#sort(("llave", "luna", "churros", "cielo"), locale: "es-u-co-trad")

== Czech (`cs`) — ch sorts as a single letter after h
#sort(("chata", "hrad", "auto", "cukr", "cesta"), locale: "cs")

== Polish (`pl`) — Ł sorts after L
#sort(("Lampa", "Łódź", "Lalka", "Łuk"), locale: "pl")

== Vietnamese (`vi`) — Complex tone marks and modified letters
#sort(("đẹp", "đi", "da", "danh", "âm", "ăn"), locale: "vi")

== Russian (`ru`) — Cyrillic alphabet
#sort(("Москва", "Астрахань", "Ярославль", "Самара"), locale: "ru")

== Greek (`el`) — Greek alphabet & accent handling
#sort(("Ωμέγα", "Άλφα", "Βήτα", "Γάμμα"), locale: "el")

== Japanese (`ja`) — Gojūon order
#sort(("さくら", "あさがお", "きく", "ひまわり"), locale: "ja")

#sort(("中文" /* チュウ */, "北京" /* ホク */, "安徽" /* アン */, "上海" /* ジョウ */), locale: "ja")

== Korean (`ko`) — Hangul syllable order

#sort(("가", "다", "나", "라"), locale: "ko")

#sort(("中文" /* 중 */, "北京" /* 배 */, "安徽" /* 안 */, "上海" /* 상 */), locale: "ko")

== Chinese — Pinyin (default, `zh`)

#sort(("中文", "北京", "安徽", "上海"), locale: "zh")

== Chinese — Stroke Order (`zh-u-co-stroke`)

#sort(("中文", "北京", "安徽", "上海"), locale: "zh-u-co-stroke")

== Chinese — Zhuyin / Bopomofo (`zh-u-co-zhuyin`)

#sort(("中文", "北京", "安徽", "上海"), locale: "zh-u-co-zhuyin")

== Chinese — Radical-Stroke Sort Order (`zh-u-co-unihan`)

#sort(("中文", "北京", "安徽", "上海"), locale: "zh-u-co-unihan")

== Numeric ordering — item2 before item10

#sort(("item10", "item2", "item1", "item20"), locale: "en", numeric: true)

== Reverse

#sort(("apple", "banana", "cherry"), locale: "en", reverse: true)

== Auto-detect from document language

#set text(lang: "de")
#sort-auto(("Zeder", "Äpfel", "Apfel"))
