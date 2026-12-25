<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/SystemFont

With the setting in effect, the Nashi-target judge reports 137/164 PASS and 27 FAIL: the 13 Latin measurements below,
the 12 of "Japanese text", and two `navigation_font_*` probes that fail by the same advance widths and are listed in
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

The answers are A1–A5 of [system-font-fallback](../../spec/UIKit/system-font-fallback.md). The three probes of other
character classes pass; the twelve below fail. Widths are of `NSString.size(withAttributes:)`; "Tokyo" is set in
Liberation Sans, and differs as the Latin strings above do.

| Probe | String | Oracle width | Target width |
|---|---|---:|---:|
| japanese_system_12 | Latin | 33.410156 | 31.347656 |
| japanese_system_12 | kana | 91.153740 | 96 |
| japanese_system_17 | kana | 129.009637 | 136 |
| japanese_system_34 | kana | 256.646168 | 272 |
| japanese_system_34 | kanji | 193.263158 | 204 |
| japanese_system_34 | mixed | 253.665319 | 268.264648 |
| japanese_bold_system_12 | kana | 91.153740 | 96 |
| japanese_bold_system_17 | kana | 129.009637 | 136 |
| japanese_bold_system_34 | Latin | 90.552140 | 97.600586 |
| japanese_bold_system_34 | kana | 256.646168 | 272 |
| japanese_bold_system_34 | kanji | 193.263158 | 204 |
| japanese_bold_system_34 | mixed | 258.412292 | 277.046875 |
| japanese_preferred_body | kana | 129.009637 | 136 |
| japanese_preferred_headline | kana | 129.009637 | 136 |
| japanese_preferred_caption1 | Latin | 33.410156 | 31.347656 |
| japanese_preferred_caption1 | kana | 91.153740 | 96 |

`japanese_ctline_12`, `japanese_ctline_17` and `japanese_ctline_34` record the font of an unknown name. The oracle's is
Helvetica; the target keeps its system face there, named `NashiSystemFont-Regular`, and no face with Helvetica's vertical
metrics. The widths of their lines match. In em:

| Value | Oracle | Target |
|---|---|---|
| Ascent, descent, leading of the font and of the Latin line | 0.770, 0.230, 0 | 0.905, 0.212, 0.033 |
| Kana line | 0.880, 0.120, 0.5 | 0.880, 0.120, 0 |
| Kanji line | 1.060, 0.340, 0 | 0.880, 0.120, 0 |
| Mixed line | 1.060, 0.340, 0.5 | 0.905, 0.212, 0.033 |

The `japanese_advance_*` probes of this area and of `SwiftUI/SystemFont` have no golden yet. Before the change they
stop on the target at `CTLineCreateWithAttributedString` (`japanese_advance_line_carets`) and
`NSString.boundingRect(with:options:attributes:context:)` (`japanese_advance_wrap_bounding_rect`), and
`japanese_advance_wrap_label` does not build for want of `UILabel.numberOfLines`.

## Variants of the system font

- `systemFont(ofSize:weight:width:)` at `.compressed`, `.condensed`, `.expanded` or any other width than `.standard` ends
  the process: the product's fonts have no face of another width.
- The monospaced system font and the digits of the fixed-width-digit one are Liberation Mono: the recorded strings are
  within the allowance, though the advances are not Apple's.
- `xHeight` of the monospaced system font at a weight that is none of the named ones ends the process: none is recorded.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIFont.swift`:214: `italicSystemFont(ofSize: 0).fontDescriptor.withSymbolicTraits([])`, then `UIFont(descriptor:size:)` at 17: the target keeps the italic face; the oracle answer is not recorded.
- Review finding open, not verified against the oracle: `docs/spec/UIKit/UIFontTextStyles.md`:562: `monospacedDigitSystemFont(ofSize:weight:).fontDescriptor.withSymbolicTraits(.traitItalic)`: the resulting font's traits, digit widths and metrics.

## Fonts of iOS asked for by name

`named_app_font_metrics` and `named_round_gothic_label_sizes` stay failing for the substitutes' widths (the first also
for the system font's `fontName`), and `named_round_gothic_label_two_lines` waits for `UILabel.numberOfLines`; the
values are in [the gaps of NamedSystemFonts](../SwiftUI/NamedSystemFonts.md).
