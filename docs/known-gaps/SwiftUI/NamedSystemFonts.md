<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/NamedSystemFonts

The behavior this area covers is in [the memo](../../spec/SwiftUI/NamedSystemFonts.md). The following is not covered.

## Cannot be matched

- The glyphs and widths of Apple's fonts. Zen Maru Gothic stands for Hiragino Maru Gothic ProN.

## Not covered

- Fonts of iOS other than `HiraMaruProN-W4`: `UIFont(name:size:)` gives nil for them, `Font.custom` the system font
  and `CTFontCreateWithName` the substitute for the system font.
- The font by its family or full name.
- The font in lists: `UIFont.familyNames`, `UIFont.fontNames(forFamilyName:)`,
  `CTFontManagerCopyAvailablePostScriptNames`, `CTFontManagerCopyAvailableFontFamilyNames`, and descriptors matched
  by family.
- Characters Zen Maru Gothic lacks, such as emoji: no other face serves them, and laying them out traps, as for
  any font but the system font.
- Metrics beyond names and sizes (bounding box, underline, traits and tables) are Zen Maru Gothic's.

## Waiting

- `UIKit/SystemFont/named_round_gothic_label_two_lines` does not build for the target: `UILabel.numberOfLines` is
  not declared.

## Open, not verified against the oracle

- The probes the [memo](../../spec/SwiftUI/NamedSystemFonts.md) lists have no golden yet. The vertical metrics, line
  heights and name lookup of the target are assumptions until they do.
- `HelveticaNeue`, `SFProText-Medium`, `SF Pro` and the system font's family name, which apps pass, are not in the
  table.

## Traps

- `CTFontCopyName` for a key other than the family, full and PostScript names (`CTFontCopyName(_:_:)`).

## Beside the item

- In UIKit a `UITextField` and Core Text draw the font; a `UILabel` draws no text on the target in any font.
