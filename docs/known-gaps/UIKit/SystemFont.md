<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/SystemFont

With the setting in effect, the Nashi-target judge reports 167/195 PASS, 27 FAIL and 1 TRAP: the 13 Latin measurements
below, the 6 probes of "Japanese text", the 4 `japanese_advance_*` probes named there, the 3 of "Fonts of iOS asked for
by name", and two `navigation_font_*` probes that fail by Latin advance widths and are listed in
[UINavigationController](UINavigationController.md). The system font is
the regular and bold face of Liberation Sans, which the probe host gives by the
setting of T6 in `docs/spec/UIKit/UIFontTextStyles.md` from `conformance/fonts`; shaping
uses the shared HarfBuzz backend. These measurements exceed the SystemFont width
allowance. The height records matched. The values below are points as
printed by the judge.

| Probe | Oracle width | Target width |
|---|---:|---:|
| caption1_country | 54.714844 | 51.357422 |
| caption1_digits | 137.490234 | 130.113281 |
| caption1_kerning | 67.992188 | 62.707031 |
| caption1_nation | 76.722656 | 72.041016 |
| caption2_country | 50.735352 | 47.077637 |
| caption2_digits | 127.515137 | 119.270508 |
| caption2_kerning | 63.099609 | 57.481445 |
| caption2_nation | 71.166992 | 66.037598 |
| footnote_country | 58.588867 | 55.637207 |
| footnote_kerning | 72.744141 | 67.932617 |
| headline_accent | 78.109790 | 82.186035 |
| title1_accent | 119.041016 | 129.212891 |
| weighted_light_accent | 74.183285 | 78.450684 |

These are replacement-face differences under T1–T5 of the spec memo.

## Japanese text

The answers and the advance rule are in [system-font-fallback](../../spec/UIKit/system-font-fallback.md). The target's
Japanese widths are the rule's. What still differs, in points:

| Probe | What | Oracle | Target |
|---|---|---:|---:|
| japanese_system_12, japanese_preferred_caption1 | width of "Tokyo" (Liberation Sans) | 33.410156 | 31.347656 |
| japanese_bold_system_34 | width of "Tokyo" (Liberation Sans) | 90.552140 | 97.600586 |
| japanese_advance_neighbour_latin | Latin and digits beside Japanese, as `Tokyo` at 12 | 33.410156 | 31.347656 |
| japanese_advance_chars_marks | `…` at 12 and 17, Liberation Sans's full em | 9.65625, 13.248047 | 12, 17 |

No rule explains these two yet. Their probes pass within the `SystemFont/` allowance:

| Probe | What | Oracle | Target | Would settle it |
|---|---|---:|---:|---|
| japanese_advance_neighbour_classes | `あＡ` at 12 and 17 | 22.788435, 32.252409 | 23.312505, 32.977372 | full-width letters, digits and signs after kana, kanji and punctuation |
| japanese_advance_weight_nine | ten kana in black at 17 | 166.879302 | 161.262047 | black at every size from 10 to 33 |

- `japanese_advance_line_carets` ends the process at `CTLineCreateWithAttributedString`: Core Text does not take the
  system `UIFont` in an attributed string, for any text. Its Japanese offsets would be the rule's, except the `Ａ` (11.394218
  on the oracle at 12, the rule gives 11.918), and its last `A` is Liberation Sans's.
- `japanese_advance_wrap_label` does not build for want of `UILabel.numberOfLines`.

`japanese_ctline_12`, `japanese_ctline_17` and `japanese_ctline_34` record the font of an unknown name. The oracle's is
Helvetica; the target keeps its system face there, named `NashiSystemFont-Regular`, and no face with Helvetica's vertical
metrics. The widths of their lines match. In em:

| Value | Oracle | Target |
|---|---|---|
| Ascent, descent, leading of the font and of the Latin line | 0.770, 0.230, 0 | 0.905, 0.212, 0.033 |
| Kana line | 0.880, 0.120, 0.5 | 0.880, 0.120, 0 |
| Kanji line | 1.060, 0.340, 0 | 0.880, 0.120, 0 |
| Mixed line | 1.060, 0.340, 0.5 | 0.905, 0.212, 0.033 |

## Variants of the system font

- `systemFont(ofSize:weight:width:)` at `.compressed`, `.condensed`, `.expanded` or any other width than `.standard` ends
  the process: the product's fonts have no face of another width.
- The monospaced system font is Liberation Mono, and the digits of the fixed-width-digit one are those of Liberation Sans
  in Mono's advance: the recorded strings are within the allowance, though the advances are not Apple's.
- `xHeight` of the monospaced system font at a weight that is none of the named ones ends the process: none is recorded.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIFont.swift`:214: `italicSystemFont(ofSize: 0).fontDescriptor.withSymbolicTraits([])`, then `UIFont(descriptor:size:)` at 17: the target keeps the italic face; the oracle answer is not recorded.
- Review finding open, not verified against the oracle: `docs/spec/UIKit/UIFontTextStyles.md`:562: `monospacedDigitSystemFont(ofSize:weight:).fontDescriptor.withSymbolicTraits(.traitItalic)`: the resulting font's traits, digit widths and metrics.

## Fonts of iOS asked for by name

`named_app_font_metrics` and `named_round_gothic_label_sizes` stay failing for the substitutes' widths (the first also
for the system font's `fontName`), and `named_round_gothic_label_two_lines` waits for `UILabel.numberOfLines`; the
values are in [the gaps of NamedSystemFonts](../SwiftUI/NamedSystemFonts.md).

- Review finding open, not verified against the oracle: `Sources/ObjCRuntime/FontBackend/JapaneseAdvances.swift`:47: `NSString.size(withAttributes:)` with the system font for U+3000, U+3005, U+309B, U+309C, U+FF5E and U+FFE5: their advances are taken from their class and are not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/ObjCRuntime/FontBackend/JapaneseAdvances.swift`:20: `NSString.size(withAttributes:)` with kana and kanji in the system font below 10 pt and above 60 pt: the advances are not verified against the oracle.
