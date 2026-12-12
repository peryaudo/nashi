# The Unicode Character Database in Nashi

Data of the Unicode Character Database, version 15.0.0, written as Swift. `LICENSE` is
https://www.unicode.org/license.txt, unchanged: the Unicode License V3 (Unicode-3.0).
`THIRD_PARTY_NOTICES.md` records each file and the data file it was written from.

`Sources/ObjCRuntime/build-frameworks` compiles `Sources/<Module>/` into the module of that name,
together with Nashi's own sources of it.

## What was taken

- `Sources/Foundation/HalfwidthFullwidthForms.swift`, from `UnicodeData.txt`
  (https://www.unicode.org/Public/15.0.0/ucd/UnicodeData.txt): the decomposition mappings tagged
  `<wide>` and `<narrow>` of the characters U+FF00 to U+FFEF, as an array of 240 entries.

## What is Nashi's own

`Sources/Foundation/String/StringWidth.swift`, which looks a character up in the table.
