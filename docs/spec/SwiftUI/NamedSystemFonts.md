<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/NamedSystemFonts

A font that iOS has and Nashi may not carry, asked for by its PostScript name in UIKit (`UIFont(name:size:)`),
SwiftUI (`Font.custom`) or Core Text (`CTFontCreateWithName`). The app's own fonts are in
[CustomFonts](CustomFonts.md), the system font in [UIFontTextStyles](../UIKit/UIFontTextStyles.md). What is left out
is in [the gaps file](../../known-gaps/SwiftUI/NamedSystemFonts.md).

## Sources

- S1: https://developer.apple.com/fonts/system-fonts/ (read 2026-12-24): "Hiragino Maru Gothic ProN W4" is a
  system font of iOS; "Hiragino Maru Gothic Pro W4" comes only for documents.

## Nashi's rules

- R1. A name is looked up among the registered fonts first, then in the table of `NamedSystemFonts.swift`, so an
  app's own font of the same name wins. Letters' case does not matter, as for a registered face
  ([CustomFonts](CustomFonts.md) O4).
- R2. The table holds `HiraMaruProN-W4`, family "Hiragino Maru Gothic ProN", full name
  "Hiragino Maru Gothic ProN W4" (S1), drawn with Zen Maru Gothic Regular (ADR-0329). The face answers to these
  names. Its glyphs, widths and vertical metrics are Zen Maru Gothic's.
- R3. No bold or italic is made up: the table has one weight of the family.

## Not probed

No golden records any of the following, so each is an assumption:

- The vertical metrics of `HiraMaruProN-W4` (`ascender`, `descender`, `leading`, `capHeight`, `xHeight`,
  `lineHeight` at a large size), and the heights of a `Text` and a `UILabel` in it, one line and several. Nashi
  takes Zen Maru Gothic's, which are not iOS's.
- Widths of Latin, digit and Japanese strings.
- `fontName`, `familyName` and the Core Text names; whether the family name, the full name or other case of letters
  find the font.
- `bold()`, `weight(_:)` and `italic()` on it.
- Which other iOS fonts the apps name, and what a name no table and no iOS font has gives in `UIFont(name:size:)`
  and `CTFontCreateWithName`.
