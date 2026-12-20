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

The Nashi-target judge reports 240/305 PASS and 65 FAIL. The two
missing-type compile probes above remain the known gaps. Every named-font
metric, lookup, descriptor, equality, resize, measurement and factory
boundary probe passes. The system and bold factory boundary probes and
unknown-style fallback probes pass. All 30 new resize and descriptor-size
boundary probes and the three nonfinite-weight probes at 17 points pass.

The width distinctions in these six probes cannot be reproduced by the
two physical faces of Liberation Sans. A planner decision is needed
about the replacement-family constraint or the exact width observations.

- `body_weight_comparison`, `bold_weight_comparison`, `headline_weight_comparison`
- `descriptor_bold_body`, `descriptor_bold_headline`, `descriptor_bold_title1`

The three descriptor probes also fail optical x-height observations, as
do `descriptor_metrics_body`, `descriptor_metrics_headline`,
`descriptor_metrics_title1`, `system_metrics_fractional` and
`system_metrics_large`.

All 49 expanded optical-size probes fail. The ratios observed at 17
do not establish the actual size and custom-weight mapping. The groups
below name the complete failing set (each row lists the three or two
suffixes for the stated prefix):

| Prefix | Suffixes |
|---|---|
| `system_xheight_black_` | `lower`, `transition`, `upper` |
| `system_xheight_bold_` | `lower`, `transition`, `upper` |
| `system_xheight_heavy_` | `lower`, `transition`, `upper` |
| `system_xheight_light_` | `lower`, `transition`, `upper` |
| `system_xheight_medium_` | `lower`, `transition`, `upper` |
| `system_xheight_regular_` | `lower`, `transition`, `upper` |
| `system_xheight_semibold_` | `lower`, `transition`, `upper` |
| `system_xheight_thin_` | `lower`, `transition`, `upper` |
| `system_xheight_ultraLight_` | `lower`, `transition`, `upper` |
| `system_xheight_custom_` | `large`, `small`, `transition` |
| `system_xheight_resize_black_from_` | `large`, `small` |
| `system_xheight_resize_bold_from_` | `large`, `small` |
| `system_xheight_resize_heavy_from_` | `large`, `small` |
| `system_xheight_resize_light_from_` | `large`, `small` |
| `system_xheight_resize_medium_from_` | `large`, `small` |
| `system_xheight_resize_regular_from_` | `large`, `small` |
| `system_xheight_resize_semibold_from_` | `large`, `small` |
| `system_xheight_resize_thin_from_` | `large`, `small` |
| `system_xheight_resize_ultraLight_from_` | `large`, `small` |

The remaining expanded optical probe is `system_xheight_resize_custom`.

The three new nonfinite-weight probes at 28 points also fail only at
x-height, reflecting the same optical-size dependency after normalization
of the weight:

- `weighted_factory_large_weight_infinity`: expected 15.093750, got 15.367188.
- `weighted_factory_large_weight_nan`: expected 14.218750, got 14.710938.
- `weighted_factory_large_weight_negative_infinity`: expected 14.218750, got 14.710938.

See [SystemFont](SystemFont.md) for the 12 shaped measurements outside
the system-font allowance.
