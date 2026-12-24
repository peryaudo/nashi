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

## Names the apps pass

A survey of the sources under `apps/` for names passed to `UIFont(name:size:)`, `Font.custom` and
`CTFontCreateWithName`, without the fonts the apps bundle: `HiraMaruProN-W4`, which the item names; `HelveticaNeue`
(dimeApp); `SFProText-Medium` (pocket-casts-ios); `SF Pro` (firefox-ios); and the family name of the system font,
read from `UIFont.systemFont(ofSize:)` (pocket-casts-ios). Names that reach a call only through a variable may be
missing.

## Probes

Ten public probes, with no golden yet, so none of R1 to R3 is verified against the oracle. There are no holdout
probes: the set is closed to what the goal counts.

| Probe (`SystemFont/`) | Records |
|---|---|
| `UIKit` `named_round_gothic_metrics` | `UIFont` names and vertical metrics at 17 and 100 |
| `UIKit` `named_round_gothic_core_text` | Core Text vertical metrics and names at 100 |
| `UIKit` `named_round_gothic_label_sizes` | `UILabel` sizes of one line at 17 and 28: Japanese, Latin, digits |
| `UIKit` `named_round_gothic_label_two_lines` | `UILabel` size of two lines |
| `UIKit` `named_font_name_lookup` | family name, full name, other case and an unknown name |
| `UIKit` `named_app_font_metrics` | what the other names above give, and their metrics |
| `SwiftUI` `named_round_gothic_text_sizes` | `Text` of one and three lines at fixed 17 and 28 |
| `SwiftUI` `named_round_gothic_text_scaled` | `relativeTo: .body` at large and accessibility3 |
| `SwiftUI` `named_round_gothic_text_styles` | `bold()`, `weight(.bold)`, `italic()` beside the plain text |
| `SwiftUI` `named_app_font_text_sizes` | `Text` in `SF Pro` and the system family name beside the system font |

## Not probed

- Widths of other strings and sizes than the probes', and the underline, bounding box, traits and tables.
