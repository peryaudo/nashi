<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/NamedSystemFonts

The behavior this area covers is in [the memo](../../spec/SwiftUI/NamedSystemFonts.md). The following is not covered.

## Cannot be matched

The glyphs and widths of Apple's fonts. M PLUS Rounded 1c stands for Hiragino Maru Gothic ProN, Liberation Sans for
Helvetica Neue and for SF Pro. These public probes record widths and stay failing for them alone; their heights and
other records match. Recorded and given widths, in points:

| Probe (`SystemFont/`) | iOS | Target |
|---|---|---|
| `UIKit` `named_round_gothic_label_sizes`, Latin at 17 and 28 | 123, 202.33 | 114.67, 188.33 |
| the same, digits at 17 and 28 | 111, 182.67 | 105.67, 173.67 |
| `UIKit` `named_app_font_metrics`, labels at 17 and 100 | 155, 910.67 | 154.33, 906.33 |
| `SwiftUI` `named_round_gothic_text_sizes`, one line at 17 and 28 | 197.67, 325.67 | 190.33, 313.33 |
| `SwiftUI` `named_round_gothic_text_scaled`, large and accessibility3 | 197.67, 430.33 | 190.33, 414.33 |
| `SwiftUI` `named_round_gothic_text_styles`, all four | 286.67 | 274.33 |
| `SwiftUI` `named_app_font_text_sizes`, system and family name | 155.33 | 154.33 |
| the same, bold | 166.67 | 162.67 |

`named_app_font_metrics` also records `.SFUI-Regular` as the system font's `fontName`; the target gives
`NashiSystemFont-Regular` ([UIFontTextStyles](../../spec/UIKit/UIFontTextStyles.md) T7).

## Waiting

- `UIKit/SystemFont/named_round_gothic_label_two_lines` does not build for the target: `UILabel.numberOfLines`, a
  member beside this area, is not declared.

## Not covered

- Fonts of iOS other than those of the memo's R2 and R4, among them the other weights of Helvetica Neue:
  `UIFont(name:size:)` gives nil for them, `Font.custom` what an unknown name gives, and `CTFontCreateWithName` gives
  them the name and metrics of Helvetica.
- The table fonts in lists: `UIFont.familyNames`, `UIFont.fontNames(forFamilyName:)`,
  `CTFontManagerCopyAvailablePostScriptNames`, `CTFontManagerCopyAvailableFontFamilyNames`, and descriptors matched
  by family.
- Characters that neither a substitute nor the system font's fallback has, such as emoji: laying them out traps.

## Traps

- `CTFontCopyName` for a key other than the family, full and PostScript names (`CTFontCopyName(_:_:)`).
- `UILabel.sizeThatFits(_:)` of an empty, broken or cut text.

## Beside the item

- SwiftUI cuts off what a glyph draws below the line of a `Text` in the round gothic: the tail of "g" in
  `Text("Hamburgefons 123")` at 34 pt is missing on the target. What iOS draws there is not recorded.
- In UIKit a `UITextField` and Core Text draw the font; a `UILabel` draws no text on the target in any font.
- Review finding open, not verified against the oracle: `Sources/UIKit/UILabel+Sizing.swift`:17: UILabel.sizeThatFits(_:) of one line in a system font (UIFont.systemFont(ofSize: 17)), or of Japanese text in UIFont(name: "HelveticaNeue", size: 17): the target gives the text width and the font's lineHeight; iOS's size is not recorded.
- Review finding open, not verified against the oracle: `Sources/CoreText/NamedFonts.swift`:14: CTFontCreateWithFontDescriptor with a name no font has and a bold or italic symbolic trait: the target gives the family name Helvetica with a NashiSystemFont- PostScript name; iOS's names and metrics are not recorded.
