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
- `UIFontMetrics` and dynamic type: other content size categories, and the change of a font when the category changes.
- Text measurement beyond one string in one font without a width limit: `NSString.boundingRect(with:options:attributes:context:)`,
  `NSAttributedString.size()`, other attributes, and drawing.
- The use of a `UIFont` as a `CTFont` by a cast, and as the value under `kCTFontAttributeName`.

## Known difference of the system font

Widths of system-font text come from the files the setting names. With the test copies of Liberation Sans they differ from the oracle. The strings beyond the `SystemFont/` allowance are
listed with both widths in [SystemFont](SystemFont.md), including the measurements of `subheadline` and the weights light and bold (S25 of the memo).

The compile probes `compile_UIFont_TextStyle_metrics` and
`compile_UIFont_Weight_symbolWeight` wait for `UIFontMetrics` and
`UIImage.SymbolWeight`, respectively.

## Faces that `conformance/fonts` lacks

Nashi has no font of its own; the host's user gives one file for each face (T6 of the memo). `conformance/fonts` has the
regular and the bold face of Liberation Sans. It has **no italic and no bold italic face**, so
`NASHI_SYSTEM_FONT_ITALIC` and `NASHI_SYSTEM_FONT_BOLD_ITALIC` stay unset in tests and probes, and a system font with the
italic trait ends the process with a message that names the variable. The probes that ask for one
fail for this reason alone, and stay with their goldens:

| Probes | The oracle records | The target gives |
|---|---|---|
| `style_traits_*_italic`, `weight_traits_*_italic`, `system_factory_traits_italic`, `bold_system_factory_traits_italic` | a descriptor and an italic font, with the weights of S21 | a trap naming the variable |
| `style_chain_<style>_<sequence>` for all 13 styles | the fonts of S23 | a trap naming the variable |
| `style_descriptor_chain_<style>_<sequence>` for body, callout, caption1, caption2, footnote, headline, title1 | the fonts of S23 | a trap naming the variable |
| `<factory>_chain_<sequence>` and `<factory>_descriptor_chain_<sequence>` for system, bold_system, weighted_system | the fonts of S23 | a trap naming the variable |

Each sequence is `bold_then_italic`, `combined_then_empty`, or `italic_then_bold`. Together with the 13 style, nine weight and two factory italic trait probes, these are the 102 traps reported by the configured-font judge.

`named_descriptor_*_italic` are not among them: they ask the registered BIZ family, which gives nil. A user who sets the two variables gets the
conversions of S21 and S23.

Without `NASHI_SYSTEM_FONT_REGULAR` or `NASHI_SYSTEM_FONT_BOLD` an app ends at its first system font of that face. Nashi looks for no
font of the host in their place (amendment of ADR-0261 in `DECISIONS.md`). The probe host and unit tests set the regular and bold paths.
The comparison launcher `tools/app-scenario` gets the same setting from `fix harness/app-scenario-fonts` in `BACKLOG.md`; until then its caller supplies these paths in the environment.

## Public judge results

With `NASHI_SYSTEM_FONT_REGULAR` and `NASHI_SYSTEM_FONT_BOLD` set to the test
copies, the Nashi-target judge reports 451/561 PASS and 110 FAIL. The independent
vertical metrics for light, regular and bold at all seven first-app sizes pass,
as do the eight preferred styles and their bold variants, the bold system factory at
all seven first-app sizes, and the named-font
metrics and measurements. The failures consist of the 102 italic-dependent
probes above, the two missing-type compile probes and the six width comparisons below.
The configured-font run of `CoreText/LineMeasure` reports 138/138 PASS, including
`font_name_matching`. `check-suites ValueTypesTests` reports OK, 17 tests.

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

## Beyond the goal, with probes on the branch

These kinds are no part of what must match ("What must match" in the memo). Their probes
stay unchanged with their goldens and get no further ones. By the judge run above
the target gives what the oracle records for all of them except the width
comparisons and the italic-dependent probes, which trap as described above. A probe of these kinds that fails in a later run is entered here with
both values. `fix UIKit/SystemFontMetricsModel` takes up the metrics model.

| Kind | Probes | What the oracle records |
|---|---|---|
| `xHeight` and `capHeight` with optical size | `system_xheight_*`, `optical_units_*`; also the last two values of every record of seven metrics | S5, S16, S22 |
| Custom weight values | `system_xheight_custom_*`, `system_xheight_resize_custom`, `optical_custom_*`, `weighted_factory_*weight_*` | S16, S20, S22 |
| Fractional, very large, zero, negative and nonfinite sizes | `system_metrics_fractional`, `system_metrics_large`, `*_factory_*`, `*_resize_*` and `*_descriptor_size_*` with such a size | S5, S17, S19 |
| Italic and combined traits | `style_traits_*_italic`, `weight_traits_*_italic`, `*_factory_traits_italic`, `named_descriptor_*_italic` | S21, S23 |
| Successive descriptor conversions | `*_chain_*` | S23 |
| Width between weights | the six of the table above | S7-S9 |
