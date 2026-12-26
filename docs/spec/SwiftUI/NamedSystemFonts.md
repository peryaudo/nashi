<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/NamedSystemFonts

A font that iOS has and Nashi may not carry, asked for by name in UIKit (`UIFont(name:size:)`), SwiftUI
(`Font.custom`) or Core Text (`CTFontCreateWithName`), and what a name that finds no font gives. The app's own fonts
are in [CustomFonts](CustomFonts.md), the system font in [UIFontTextStyles](../UIKit/UIFontTextStyles.md). What is left
out is in [the gaps file](../../known-gaps/SwiftUI/NamedSystemFonts.md).

## Sources

- S1: https://developer.apple.com/fonts/system-fonts/ (read 2026-12-24): "Hiragino Maru Gothic ProN W4" is a
  system font of iOS; "Hiragino Maru Gothic Pro W4" comes only for documents.
- The goldens of the `named_*` probes of `UIKit/SystemFont` and `SwiftUI/SystemFont`.

## Rules

- R1. A name is looked up among the registered fonts first, then in the table of `NamedSystemFonts.swift`, so an
  app's own font of the same name wins. The PostScript, family and full names find the font, in any case of letters
  (`named_font_name_lookup`). An unknown name gives nil from `UIFont(name:size:)`.
- R2. A table font answers to iOS's names and has iOS's vertical metrics, in thousandths of the size
  (`named_round_gothic_metrics`, `named_round_gothic_core_text`, `named_app_font_metrics`). Its glyphs and widths are
  the substitute's. A line is as high as `ascender - descender`; the leading is not added
  (`named_round_gothic_label_sizes`, `named_round_gothic_text_sizes`).

  | Name | Substitute | ascender | descender | leading | capHeight | xHeight |
  |---|---|---|---|---|---|---|
  | `HiraMaruProN-W4` | M PLUS Rounded 1c Regular (ADR-0329) | 880 | -120 | 500 | 771 | 547 |
  | `HelveticaNeue` | Liberation Sans Regular, the system font's file | 952 | -213 | 28 | 714 | 517 |

- R3. No bold or italic is made up: the table has one weight of each family, and `bold()`, `weight(_:)` and `italic()`
  change no size of a text in the round gothic (`named_round_gothic_text_styles`).
- R4. `.AppleSystemUIFont`, the `familyName` of the system font, names the system font: `UIFont(name:size:)` gives it,
  and `Font.custom` takes it with any weight (`named_app_font_metrics`, `named_app_font_text_sizes`). `SF Pro` and
  `SFProText-Medium` give nil (`named_app_font_metrics`).
- R5. `CTFontCreateWithName` of a name that finds no font gives Helvetica's PostScript name and vertical metrics
  (`named_font_name_lookup`, `japanese_ctline_17`). The descriptor copied from that font holds the name `Helvetica` and
  makes the same font again (Nashi's choice, not probed).
- R6. SwiftUI draws a plain text in a name that finds no font with Helvetica's widths, which Liberation Sans shares, on
  a line of 1.15 sizes (`unknown_face`, `named_app_font_text_sizes`). With a weight, `bold()`, `italic()` or
  `monospacedDigit()` it takes the system font, as before.
- R7. A table font takes the system font's fallback for the characters its substitute lacks.
- R8. A `UILabel` asked with `sizeThatFits(_:)` for one line that fits is as wide as its text and as high as the
  font's line, each rounded up to a pixel (`named_round_gothic_label_sizes`, `named_app_font_metrics`).

## The weight of the round gothic

The face that stands for `HiraMaruProN-W4` is the Regular of M PLUS Rounded 1c, not its Medium (ADR-0377). Both are
version 1.060 from the google/fonts commit of ADR-0329; the Medium was measured and is not vendored.

Ink is the sum of the darkness of the pixels of black `Text` on white, drawn by the target at a scale of 3:
"あいうえお" at 60 pt, "かきくけこさし" at 40, "たちつてとなにぬねのはひ" at 20 and "Hamburgefons 123" at 34. The
Medium's ink over the Regular's is 1.326, 1.333, 1.328 and 1.310 (the ratios of the fonts' outline areas agree within
0.001). The Regular's ink over iOS's, from the comparison that asked for this measurement, multiplied by these, gives
the Medium's:

| Ink over iOS's | kana 60 | kana 40 | kana 20 | Latin, digits 34 | mean distance from 1 |
|---|---|---|---|---|---|
| Regular | 0.91 | 0.88 | 0.90 | 0.75 | 0.140 |
| Medium | 1.21 | 1.17 | 1.20 | 0.98 | 0.148 |

The Medium is nearer for Latin and digits only and too heavy for kana, so on the mean of the four it is not nearer.
The mean of the four ratios is 0.86 and 1.14, equally far from 1 within the two digits of the Regular's numbers.

Widths in points, iOS's from the goldens of `named_round_gothic_label_sizes`, `named_round_gothic_text_sizes`,
`named_round_gothic_text_scaled` and `named_round_gothic_text_styles`:

| Text | iOS | Regular | Medium |
|---|---|---|---|
| Latin label at 17, 28 | 123, 202.33 | 114.67, 188.33 | 116.33, 191.67 |
| Digit label at 17, 28 | 111, 182.67 | 105.67, 173.67 | 107.33, 176.67 |
| Mean error of these four | | 5.86% | 4.32% |
| Japanese label at 17, 28 | the same as both | | |
| Mixed line at 17, 28 | 197.67, 325.67 | 190.33, 313.33 | 191.67, 315.33 |
| Mixed line at accessibility3 | 430.33 | 414.33 | 416.67 |
| Styled line | 286.67 | 274.33 | 277 |

A Latin line at 34 pt, 0.949 as wide as iOS's in the Regular, is 1.019 times that in the Medium, so 0.967.

## Names the apps pass

A survey of the sources under `apps/` for names passed to `UIFont(name:size:)`, `Font.custom` and
`CTFontCreateWithName`, without the fonts the apps bundle: `HiraMaruProN-W4`, which the item names; `HelveticaNeue`
(dimeApp); `SFProText-Medium` (pocket-casts-ios); `SF Pro` (firefox-ios); and the family name of the system font,
read from `UIFont.systemFont(ofSize:)` (pocket-casts-ios). Names that reach a call only through a variable may be
missing.

## Ended the process

`UILabel.sizeThatFits(_:)` of an empty or broken text, or of a line that does not fit the proposal, reaches
`nashiUnimplemented`: none is recorded.

## Not probed

- R6: the baseline of an unknown name (Nashi: Liberation Sans's ascender, 0.905 sizes, the rest of the 1.15 below),
  and an unknown name with a weight or a style.
- R7: which face iOS takes for Japanese text in `HelveticaNeue`.
- R8 for a system font.
- Lookup of `HelveticaNeue` by its family name (Nashi: R1).
- Underline, bounding box, traits and tables of a table font (Nashi: the substitute's).
