<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/CustomFonts

The behavior this area covers is in [the memo](../../spec/SwiftUI/CustomFonts.md). The following is not covered.
Unless marked "declared", the name has no declaration on the target. "Declared" here means that it traps when used.

## Beside the item's goal

- `Font.system(_:design:weight:)`, declared. `system(_:design:)` and the non-optional `system(size:weight:design:)`
  (both deprecated).
- `Font.init(_:)` from a `CTFont`, `monospaced()`, `smallCaps()`, `lowercaseSmallCaps()`, `uppercaseSmallCaps()`,
  `width(_:)`, `leading(_:)`, `pointSize(_:)`, `scaled(by:)`, `resolve(in:)`, `Font.default`, `Font.Width`,
  `Font.Leading`, `Font.Context`, `Font.Resolved`, and `bold(_:)`, `italic(_:)`, `monospaced(_:)`,
  `smallCaps(_:)` on `Font`.
- The `Decodable` and `Encodable` conformances of `Font.TextStyle`; `extraLargeTitle` and `extraLargeTitle2`
  (visionOS).
- `Text` and `View`: `monospaced`, `fontDesign`, `fontWidth`, `underline`, `strikethrough`, `kerning`, `tracking`,
  `baselineOffset`; `View.fontWeight(_:)`; `dynamicTypeSize`.
- `VerticalAlignment.init(_:)`, `combineExplicit(_:)` and `View.alignmentGuide(_:computeValue:)`
  ([Layout](Layout.md)).

## Cannot be matched

- The glyphs and widths of the `rounded` and `serif` designs: the system font setting has no such face (R3).
- Widths of system-font text in general, judged by the `SystemFont/` tolerance.
- Italic Japanese in the system font is drawn upright
  ([UIFontTextStyles](../UIKit/UIFontTextStyles.md) gaps).

## Traps

- A baseline alignment anywhere but in an `HStack` or `ZStack` (`frame(alignment:)`, `overlay`, `background`).
- A stack aligned by a baseline that holds a view whose baselines Nashi does not know: controls (`Toggle`,
  `Slider`, `Picker`), lists, navigation containers, `GeometryReader`, hosted UIKit views, gradients, and any
  container of one of these. Text, shapes, colors, images, spacers and dividers are known.

## Added beside the item

- The default tail truncation of a text cut by a proposed height, as far as
  `baseline_under_small_proposal` and `wrapped_text_cut_by_height` show it. Truncation modes and line limits stay
  uncovered ([Text](Text.md)).

## Probes the setting's faces cannot meet

The system font setting is Liberation Sans. It has no face for most of the nine weights, its digits are already
of one width, and its italic is not wider than its upright. These public probes of `SwiftUI/SystemFont/` record
widths or size comparisons that depend on such faces, so those records wait for a setting that has them. They
stay as recorded:

- `fonts_nine_weights`: the widths of the nine weights.
- `fonts_fixed_digits_sized`, `fonts_fixed_digits_styles_and_orders`: proportional digits without
  `monospacedDigit()` and the widths of fixed digits.
- `fonts_italic_forms`, `fonts_italic_with_bold`: an italic wider than the upright form.

What does not depend on the faces is observed apart, by `fonts_weights_agree_with_uikit` and
`fonts_fixed_digits_equalize_only_digits`, and for `italic()` by `custom_italic_without_italic_face` and
`system_font_value_equality` of `SwiftUI/CustomFonts/`.

## Probes that see an earlier probe's fonts

The probes of an area run in one process on the target, and their helper unregisters the test fonts only under
`canImport(Darwin)`, so a bold face an earlier probe registered stays. These two public probes, which expect none,
fail in a run of the area and pass when run alone:

- `custom_bold_without_bold_face`
- `custom_italic_without_italic_face`

## Not settled by any probe of this item

- The face shown for a name no font has ([Text](Text.md)).
- Italic and bold-italic faces of a custom family: `conformance/fonts` has none.
- Baselines through modifiers other than padding, frames, backgrounds and those that only draw or act.
- Baselines of a `Button` (Nashi: those of its label).
- Sizes that are zero, negative or not finite.
