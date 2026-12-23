<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIFontTextStyles

What the area leaves out. The memo is `docs/spec/UIKit/UIFontTextStyles.md`. `api-docs/UIKit.json` holds every member the pages of
`UIFont` (https://developer.apple.com/documentation/uikit/uifont) and of its three nested types list, read on 2026-12-19.

## Declared, to stay trapping

Outside the goal of the area; each reaches `nashiUnimplemented`.

- `systemFont(ofSize:weight:width:)`, `monospacedSystemFont(ofSize:weight:)` and
  `monospacedDigitSystemFont(ofSize:weight:)`: the setting has no monospaced face and the width variants are out of scope.
- `italicSystemFont(ofSize:)` as a standalone factory remains out of scope;
  an italic system descriptor conversion uses the italic faces of the setting (T6 of the memo).
- `UIFontDescriptor.withSymbolicTraits(_:)` with unsupported trait bits traps pending observation. Named italic conversions now return nil if the requested face is unavailable, as observed for the BIZ faces.
- `familyNames` and `fontNames(forFamilyName:)`: the list of fonts installed on a device.
- `fontName` and `familyName` of a system font, whose face on the target is another one.
- Archiving: `init(coder:)` and `encode(with:)`.
- `preferredFont(forTextStyle:compatibleWith:)` with traits that are not nil. `UITraitCollection` has no initializer on the target, so no
  app code can reach it yet. The seven baseline probes of `UIKit/SystemFontMetrics` need
  `UITraitCollection(preferredContentSizeCategory:)` and wait for the area of trait collections.

## Not declared

The target has no declaration of a type in the signature, so the compile probes of these entries fail there.

| Missing type | Member |
|---|---|
| `UIFontMetrics` | `UIFont.TextStyle.metrics` |
| `UIImage.SymbolWeight` | `UIFont.Weight.symbolWeight()` |

## Without an entry

- `UIFontDescriptor` (https://developer.apple.com/documentation/uikit/uifontdescriptor) beyond `pointSize`, `postscriptName`, `symbolicTraits`,
  `withSymbolicTraits(_:)`, `traitBold` and `traitItalic`: its initializers, attributes, matching, designs, the text-style factories, its
  conformances and its archiving. The type is under the area `UIKit/UIFontDescriptor`, with `membersTranscribed` false.
- `UIFontMetrics` and dynamic type: other content size categories, and the change of a font when the category changes. SwiftUI's text styles
  alone follow `sizeCategory` (the memo's "Content size categories").
- Text measurement beyond one string in one font without a width limit: `NSString.boundingRect(with:options:attributes:context:)`,
  `NSAttributedString.size()`, other attributes, and drawing.
- The use of a `UIFont` as a `CTFont` by a cast, and as the value under `kCTFontAttributeName`.

## Known difference of the system font

Widths of system-font text come from the files the setting names. With the test copies of Liberation Sans they differ from the oracle. The strings beyond the `SystemFont/` allowance are
listed with both widths in [SystemFont](SystemFont.md), including the measurements of `subheadline` and the weights light and bold (S25 of the memo).

The compile probes `compile_UIFont_TextStyle_metrics` and
`compile_UIFont_Weight_symbolWeight` wait for `UIFontMetrics` and
`UIImage.SymbolWeight`, respectively.

## Japanese text in the system font

The fallback is `docs/spec/UIKit/system-font-fallback.md` (answers A1–A5). What it cannot match of the recorded values,
with both values per probe in [SystemFont](SystemFont.md):

- Kana widths of `NSString.size(withAttributes:)`: the oracle's are narrower than one em, BIZ UDGothic's are one em.
- Kanji widths at 34: 193.263158 on the oracle, 204 on the target; a mixed string at 34 differs with them.
- Ascent, descent and leading of a `CTLine` with kana or kanji: BIZ UDGothic has 0.880, 0.120 and 0 em for both, the
  oracle's kana face a leading of 0.5 em and its kanji face 1.06 and 0.34 em.

Height and vertical metrics of the system `UIFont` match.

No record gives the `CTFont` of the system font: its metrics, its name, or the bounds and width of its `CTLine` for these
strings. The `japanese_ctline_*` probes made a font by an unknown name, which is Helvetica. The target declares no
constructor of the system `CTFont` (`CTFontCreateUIFontForLanguage`), so whether it could match those values is open.

Limits that no record covers:

- Only the weights regular and bold exist. An italic system font draws Japanese upright.
- BIZ UDGothic lacks Hangul, many Chinese characters and emoji; such text stays unimplemented (a `UILabel` draws the Latin
  face's missing glyph, as before).
- SwiftUI `Text` wraps at spaces and hyphens, and otherwise wherever the width is exceeded, without Japanese prohibition rules.

## Public judge results

With the four faces of the setting (T6 of the memo), the Nashi-target judge reports 553/561 PASS and 8 FAIL: the two
missing-type compile probes and the six width comparisons below.

The two missing-type compile probes remain known gaps:
`compile_UIFont_TextStyle_metrics` waits for `UIFontMetrics` and
`compile_UIFont_Weight_symbolWeight` waits for `UIImage.SymbolWeight`.

The six exact width comparisons cannot be reproduced by two upright faces. The planner has put them outside the goal
(amendment of ADR-0261 on result n515 in `DECISIONS.md`); they stay with their
goldens and fail.

Each compares the width of one string in the font under test with its width in
named weights of the same size. The oracle column is what the goldens record.
The target column is confirmed by the judge: regular serves the weights below
semibold, bold serves semibold and above.

| Probe | Record | Equal width on the oracle | Equal width on the target |
|---|---|---|---|
| `body_weight_comparison` | `sameWidth` | regular | ultraLight to medium |
| `bold_weight_comparison` | `sameWidth` | semibold | semibold to black |
| `headline_weight_comparison` | `sameWidth` | semibold | semibold to black |
| `descriptor_bold_body` | `0.0.sameWidth`, `20.0.sameWidth` | semibold, not bold | semibold and bold |
| `descriptor_bold_headline` | `0.0.sameWidth` | semibold, not bold | semibold and bold |
| `descriptor_bold_headline` | `20.0.sameWidth` | neither semibold nor bold | semibold and bold |
| `descriptor_bold_title1` | `0.0.sameWidth`, `20.0.sameWidth` | bold, not semibold | semibold and bold |

See [SystemFont](SystemFont.md) for the 13 shaped measurements outside
the system-font allowance.

- Review finding open, not verified against the oracle: `Sources/UIKit/UIFont.swift`:404: The height NSString.size(withAttributes:) returns for a named font with nonzero leading (for example LiberationSans-Regular), with one line or several, is not verified against the oracle.
