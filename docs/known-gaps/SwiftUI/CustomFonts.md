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

## Added beside the item

- `Color.blue` as a shape style, the system blue, which the baseline probes paint with.

## Not settled by any probe of this item

- The face shown for a name no font has ([Text](Text.md)).
- Italic and bold-italic faces of a custom family: `conformance/fonts` has none.
- Baselines through modifiers other than padding, frames, backgrounds and those that only draw or act.
- Baselines of controls (`Button`, `Toggle`, `TextField`, `Label`), of lists and of hosted UIKit views.
- Sizes that are zero, negative or not finite.
