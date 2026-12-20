<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/UIFontTextStyles

What the area leaves out. The memo is `docs/spec/UIKit/UIFontTextStyles.md`. `api-docs/UIKit.json` holds every member the pages of
`UIFont` (https://developer.apple.com/documentation/uikit/uifont) and of its three nested types list, read on 2026-12-19.

## Declared, to stay trapping

Outside the goal of the area; each reaches `nashiUnimplemented`.

- `systemFont(ofSize:weight:width:)`, `monospacedSystemFont(ofSize:weight:)` and
  `monospacedDigitSystemFont(ofSize:weight:)`: the selected replacement family is proportional and the width variants are out of scope.
- `italicSystemFont(ofSize:)` as a standalone factory remains out of scope;
  italic system descriptor conversions use the installed italic faces.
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

The Nashi-target judge reports 449/517 PASS and 68 FAIL. The two
missing-type compile probes remain known gaps. All named-font behavioral
probes, original metrics probes, independent descriptor metric probes,
resize/descriptor boundary probes and nonfinite-weight boundary probes
pass. All named italic and combined availability probes pass. The new
chain probes match the recorded traits and availability; the three title2
chains retain an x-height difference.

The six exact width comparisons cannot be reproduced by the two upright
physical faces of Liberation Sans. A planner decision is needed about
the replacement-family constraint or the exact width observations.

- `body_weight_comparison`, `bold_weight_comparison`, `headline_weight_comparison`
- `descriptor_bold_body`, `descriptor_bold_headline`, `descriptor_bold_title1`

The other 60 failing probes record optical-size rounding differences.
The model now uses the full named-weight profiles at the two plateaus
and two changes of slope, interpolates in size and weight, and rounds
to a design unit. The remaining recorded differences are in x-height;
for example regular at 18 expected 9.457031 and got 9.465820, and bold
at 22 expected 11.666016 and got 11.655273. The custom weight 0.125 at
17 expected 8.989746 and got 8.981445. Each of these differences is one
design unit at its respective point size. The exact intermediate mapping
remains to be established. The finer normalized records confirm the
step transitions but leave the unrounded anchor values and exact
weight/optical transform unresolved.

- `style_traits_title2_bold`, `style_chain_title2_bold_then_italic`, `style_chain_title2_combined_then_empty`, `style_chain_title2_italic_then_bold`
- `system_xheight_black_transition`, `system_xheight_bold_transition`
- `system_xheight_custom_large`, `system_xheight_custom_small`, `system_xheight_custom_transition`
- `system_xheight_heavy_transition`, `system_xheight_light_transition`, `system_xheight_medium_transition`
- `system_xheight_regular_lower`, `system_xheight_regular_transition`
- `system_xheight_resize_custom`, `system_xheight_resize_heavy_from_large`, `system_xheight_resize_heavy_from_small`
- `system_xheight_semibold_lower`, `system_xheight_semibold_transition`, `system_xheight_thin_transition`, `system_xheight_ultraLight_transition`

The finer sampling probes that fail are named below by prefix and suffix.
Their printed normalized differences are one design unit.

| Prefix | Suffixes |
|---|---|
| `optical_custom_fine_0_35_` | `18_0` |
| `optical_custom_units_0_125_` | `17_0`, `20_5`, `26_0`, `28_0` |
| `optical_custom_units_0_35_` | `17_0`, `18_0`, `19_25`, `26_0`, `28_0` |
| `optical_units_black_` | `19_25` |
| `optical_units_bold_` | `18_0`, `19_25`, `20_5`, `26_0` |
| `optical_units_heavy_` | `19_25`, `20_5`, `26_0` |
| `optical_units_light_` | `18_0`, `20_5`, `26_0` |
| `optical_units_medium_` | `18_0`, `19_25`, `20_5`, `26_0` |
| `optical_units_regular_` | `18_0`, `19_25`, `20_5`, `26_0` |
| `optical_units_semibold_` | `18_0`, `19_25`, `20_5`, `26_0` |
| `optical_units_thin_` | `18_0`, `19_25`, `26_0` |
| `optical_units_ultraLight_` | `19_25`, `20_5`, `26_0` |


See [SystemFont](SystemFont.md) for the 12 shaped measurements outside
the system-font allowance.
