<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/TextModifiers

The behavior this area covers is in [the memo](../../spec/SwiftUI/TextModifiers.md). The following is not covered. None of these names has a
declaration on the target unless it says "declared". Pages are under https://developer.apple.com/documentation/swiftui, read 2026-12-24.

## Members beside those of the item's goal

- `View.tracking(_:)`, `Text.tracking(_:)`; `View.allowsTightening(_:)` and `EnvironmentValues.allowsTightening`; `baselineOffset`, `lineHeight(_:)`,
  `textScale`, `textRenderer`, `typesettingLanguage`, `writingDirection(strategy:)`, `multilineTextAlignment(strategy:)`, `textSelectionAffinity(_:)`,
  `flipsForRightToLeftLayoutDirection(_:)`, and the other modifiers listed under `view-text-and-symbols`.
- `Text.LineStyle.single`, `init(pattern:color:)` and `init(nsUnderlineStyle:)`, and its conformances to `Equatable`, `Hashable` and `Sendable`. They
  serve the attributes of an `AttributedString`, which belongs to `SwiftUI/TextContents`. `Text.LineStyle` is declared without members so that
  `Text.LineStyle.Pattern` has its place.

## Behavior beside the goal

- The menu, the handles and copying of a selected text: the goal asks for frames and lines. `textSelection` draws nothing while nothing is touched.
- `lineLimit` on a vertical `TextField` ([W10052](https://developer.apple.com/videos/play/wwdc2022/10052/)), which belongs to the text field areas.
- Negative or non-finite arguments beyond what the memo's questions name.
- Widths in the system font: judged by the tolerance of `SystemFont/` ([SystemFont](../UIKit/SystemFont.md)).
- Single pixels of lines and glyphs beyond PROMPT.md §7.6.
- The modifiers on texts the system draws itself: navigation and tab titles and the labels of pickers and search fields.
- The accessibility label of a text under `textCase`: the target gives the text as written. The oracle records no label of a `Text` in a probe's
  host window; a recording of an app under an accessibility client could settle it.

The general text gaps are in [Text](Text.md); its entries on truncation, line limits, scaling, fixed size, case, kerning, underline and
strikethrough are taken up by this area.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewEngine.swift`:465: `Text.underline(_:color:)` and `strikethrough(_:color:)` with an explicit color on a text whose foreground style is a gradient: the color of the line.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/TextLayout.swift`:193: `underline` and `strikethrough` on right-to-left text whose lines end in a space: where the line starts and ends.
