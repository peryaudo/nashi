<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIFontTextStyles

What the area leaves out. The memo is `docs/spec/UIKit/UIFontTextStyles.md`. `api-docs/UIKit.json` holds every member the pages of
`UIFont` (https://developer.apple.com/documentation/uikit/uifont) and of its three nested types list, read on 2026-12-19.

## Declared, to stay trapping

Outside the goal of the area; each reaches `nashiUnimplemented`.

- `systemFont(ofSize:weight:width:)`, `italicSystemFont(ofSize:)`, `monospacedSystemFont(ofSize:weight:)` and
  `monospacedDigitSystemFont(ofSize:weight:)`: the two faces of the replacement family have no such variants.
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
- `UIFontMetrics` and dynamic type: other content size categories, and the change of a font when the category changes.
- Text measurement beyond one string in one font without a width limit: `NSString.boundingRect(with:options:attributes:context:)`,
  `NSAttributedString.size()`, other attributes, and drawing.
- The use of a `UIFont` as a `CTFont` by a cast, and as the value under `kCTFontAttributeName`.

## Known difference of the system font

Widths of system-font text come from Liberation Sans and differ from the oracle. The strings beyond the `SystemFont/` allowance are to be
listed here once the probes have been judged; the estimate is in `docs/spec/UIKit/system-font-trial.md`.

The compile probes `compile_UIFont_TextStyle_metrics` and
`compile_UIFont_Weight_symbolWeight` wait for `UIFontMetrics` and
`UIImage.SymbolWeight`, respectively.

## Public judge results

The Nashi-target judge reports 170/194 PASS, 4 FAIL and 20 TRAP.

The two missing-type compile probes above are the two compile failures.
The following probes trap because UIKit is built before CoreText in
`tools/build`; UIKit cannot use the existing CoreText registered-font
registry and HarfBuzz shaper. A build-order and shared-font-backend item
is required before implementing named fonts and string measurement:

- `body_weight_comparison`, `bold_weight_comparison`, `headline_weight_comparison`
- `descriptor_bold_body`, `descriptor_bold_headline`, `descriptor_bold_title1`
- `named_descriptor_bold`, `named_equality`, `named_face_bold`, `named_face_regular`, `named_lookup`
- `named_measure_bold_plain`, `named_measure_bold_spaces`, `named_measure_regular_plain`, `named_measure_regular_spaces`
- `named_metrics_bold_fractional`, `named_metrics_bold_larger`, `named_metrics_regular_fractional`, `named_metrics_regular_larger`
- `named_resize`

`system_metrics_fractional` and `system_metrics_large` fail at x-height.
The regular-weight factor at 17 does not predict the optical-size changes
at 19, 20, 28, 34 and 100. The optical-size rule needs more observation.

See [SystemFont](SystemFont.md) for the 42 measurement traps.


## Exact system width comparisons

Even with the shaping backend available, the selected regular and bold
Liberation Sans faces cannot reproduce the distinct width equality arrays
in `body_weight_comparison`, `bold_weight_comparison`,
`headline_weight_comparison`, `descriptor_bold_body`,
`descriptor_bold_headline` and `descriptor_bold_title1`.
The oracle distinguishes weights which share a replacement face and, at
20 points, distinguishes a resized headline descriptor from both
semibold and bold system factories. The memo's replacement-family
constraint and the existing probes are retained. A planner decision is
needed for this residual difference. Independent descriptor metric and
bold object-equality probes allow the remaining observations to be judged.
