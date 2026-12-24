<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/CustomFonts

Spec memo for `Font.custom`, `Font.TextStyle`, `Font.system`, `bold()`, `italic()`, `monospacedDigit()` and the
alignment of a stack by first and last text baseline. `Text`, the text styles and `bold()` on `Text` are in
[Text](Text.md), the app's fonts in [AppFonts](../UIKit/AppFonts.md), the metrics of the system font and its
variants in [UIFontTextStyles](../UIKit/UIFontTextStyles.md), content size categories in
[UIFontMetrics](../UIKit/UIFontMetrics.md), and stacks in [Layout](Layout.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/CustomFonts.md). The oracle has not run for this area.

## Sources

Read 2026-12-23, one page at a time, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [font] | S/font |
| [custom] [rel] [fixed] | S/font/custom(_:size:), S/font/custom(_:size:relativeto:), S/font/custom(_:fixedsize:) |
| [apply] | S/applying-custom-fonts-to-text |
| [style] | S/font/textstyle and member pages |
| [sys] [sysStyle] | S/font/system(size:weight:design:), S/font/system(_:design:weight:) |
| [design] [weight] | S/font/design, S/font/weight |
| [bold] [italic] [digit] | S/font/bold(), S/font/italic(), S/font/monospaceddigit() |
| [text] | S/text/bold(_:), S/text/italic(), S/text/italic(_:), S/text/monospaceddigit() |
| [view] | S/view/bold(_:), S/view/italic(_:), S/view/monospaceddigit() |
| [valign] | S/verticalalignment, S/verticalalignment/firsttextbaseline, S/verticalalignment/lasttextbaseline |
| [align] | S/alignment/leadingfirsttextbaseline, S/alignment/trailinglasttextbaseline |
| [stack] | S/aligning-views-within-a-stack |

## Scope

In scope, to work on the target with the faces of `conformance/fonts` and of the system font setting:
`Font.custom(_:size:)`, `custom(_:size:relativeTo:)`, `custom(_:fixedSize:)`; `Font.TextStyle`;
`Font.system(size:weight:design:)` with all nine weights and four designs; `bold()`, `italic()` and
`monospacedDigit()` on `Font`, `Text` and `View`, with `Text.bold(_:)` and `Text.italic(_:)`; and
`VerticalAlignment.firstTextBaseline` and `lastTextBaseline` with the six `Alignment` members made of them.
`Font.system(_:design:weight:)` is declared and left out. At most 60 public probes: those that judge test
fonts, values and compilation under `SwiftUI/CustomFonts/`, and, as PROMPT.md §7.1 requires, those of the system
font under `SwiftUI/SystemFont/` with names that start with `fonts_`.

The `api-docs` entries stand under the area of their owner type (`SwiftUI/Font`, `TextType`, `View`,
`VerticalAlignment`, `Alignment`).

## Documented behavior

Fonts

- D1. A `Font` is resolved when it is used, in the environment of that place [font].
- D2. `custom(_:size:)` gives the named font at `size`, scaling with Dynamic Type as the body style does;
  `custom(_:size:relativeTo:)` scales as the given style does; `custom(_:fixedSize:)` does not scale
  [custom] [rel] [fixed] [apply].
- D3. The name is the font's PostScript name. A font SwiftUI cannot get is shown in the default system font [apply].
- D4. SwiftUI does not make up bold or italic styling for a custom font. Where the font has weighted or italic
  variants, `weight(_:)` and `italic()` choose them [apply].
- D5. `system(size:weight:design:)` gives the system font at a size with a weight and a design. A weight or design
  left out may be chosen from the context and need not be regular and default there [sys].
- D6. The designs are `default`, `serif`, `rounded` and `monospaced` [design]. For what they are in UIKit see
  [UIFontDescriptor](../UIKit/UIFontDescriptor.md) D13.
- D7. `bold()` adds bold or emphasized styling; for a text style that can be its emphasized form, often semibold,
  which differs from `weight(.bold)` [bold].
- D8. `italic()` adds italics [italic] [text]. `bold(_:)` and `italic(_:)` on `Text` and `View` apply to their text
  [text] [view]; their Boolean says whether the styling is active.
- D9. `monospacedDigit()` gives digits of one width and leaves other characters as they were. A font without such
  digits stays unchanged [digit] [text] [view].
- D10. `Font.TextStyle` names the styles of dynamic text; it conforms to `CaseIterable`, `Codable`, `Equatable`,
  `Hashable` and `Sendable` [style]. The extra large styles are for visionOS and are not declared.

Baselines

- D11. `firstTextBaseline` is the baseline of the top-most text of a view, `lastTextBaseline` of the bottom-most
  [valign]. A view without text has both at its bottom [valign] [stack].
- D12. A stack brings the guide of its alignment of all its children together [valign] [stack]. Descenders lie
  below the baseline [valign].
- D13. The six `Alignment` members join `leading`, `center` or `trailing` with one of the two baselines [align].

## Observed for other areas

These are goldens of `SwiftUI/SystemFont` and `SwiftUI/Text` and are recorded in [Text](Text.md):

- `custom_face`: `custom(_:fixedSize:)` with a registered face is as wide as `UIFont(name:size:)` shows it.
- `SystemFont/bold_styles`: emphasized `largeTitle`, `title` and `title2` are as wide as explicit bold, the other
  eight styles as semibold.
- `SystemFont/weight_order`: of `bold()` and `weight(_:)` on one text, the first applied gives the width.
- `SystemFont/style_heights`: each text style's line height is that of `UIFont.preferredFont(forTextStyle:)`.
- `SystemFont/unknown_face_comparison`: an unknown name is not shown with the metrics of the plain system font;
  which face it is stays open.

## Nashi's rules

- R1. System font weights and italics are those of UIKit's system font
  ([UIFontTextStyles](../UIKit/UIFontTextStyles.md) T4, T6, T11): the faces of the setting.
- R2. The monospaced design takes the monospaced faces of the setting (T12). `monospacedDigit()` on a system
  font takes what `UIFont.monospacedDigitSystemFont` takes (T11b).
- R3. The setting has no rounded or serif face and no Apple face can be used. Those designs take the faces of the
  default design unless a golden shows a rule the setting can meet; their glyph shapes are not matched.
- R4. A custom font never gets synthesized italic or bold (D4).

## Unspecified: confirm with a probe

Widths are recorded with test fonts by name (exact) or in `SystemFont/`-tolerance text records. `UIFont` and
`NSString.size` in the same probe give the comparison where platforms differ.

Scaling

- Q1. `custom(_:size:)` under `\.sizeCategory` of `extraSmall`, `large`, `extraExtraExtraLarge` and
  `accessibilityExtraExtraExtraLarge`: size 17 and a size such as 10 or 100. Candidates: the value of
  `UIFontMetrics(forTextStyle: .body).scaledValue(for:)`, the point size of its `scaledFont(for:)` (a whole
  number), or the unrounded ratio. Sizes whose scaled value is no whole number tell them apart.
- Q2. `relativeTo:` for each of the eleven styles at one category away from `large`: which table each takes.
  `relativeTo: .body` against `custom(_:size:)`. Records of all styles in one probe.
- Q3. `fixedSize:` under those categories (expected unchanged, D2), and a text style and
  `system(size:)` under them: whether `system(size:)` scales.
- Q4. Size 0, negative, and fractional sizes such as 16.5 (positive ones; the others are outside the bound).

Names and custom faces

- Q5. `custom` by family name, by full name, and by the PostScript name of the bold face: which face.
- Q6. `weight(_:)` of each of the nine values on a custom regular face with a registered bold face: the weight at
  which the bold face is taken. Also on a custom bold face with `weight(.regular)`: back to regular or kept bold.
- Q7. `bold()` on a custom regular face and on a custom face without a bold variant.
- Q8. `italic()` on a custom face without an italic face (expected unchanged, D4).
- Q9. `monospacedDigit()` on a custom face, whose digits here may already be of one width.

System font

- Q10. The widths of each of the nine weights at one size, by `system(size:weight:)`, against
  `UIFont.systemFont(ofSize:weight:)`; heights too.
- Q11. Each design at 17 and 34: width and height of a string with letters and digits, and height against the
  default design. For `monospaced`, `iii` against `WWW`.
- Q12. `design: .monospaced` with a weight; `weight: nil` against `.regular`, outside and inside a list header.
- Q13. `italic()` on the system font and on `body` and `headline`: width and height against the upright form.
  `italic()` with `bold()`, in both orders.
- Q14. `monospacedDigit()` on `system(size:)`, on `body` and on `headline`: `111111` against `000000` and against
  letters; with `bold()` and with `weight(_:)` in both orders.

Modifiers and values

- Q15. `bold()`, `italic()` and `monospacedDigit()` on a `View` against the same on `Text` and inside `.font(_:)`;
  whether a `Text`'s own setting or the outer view's wins; `bold(false)` and `italic(false)` on a `Text` under a
  view that is bold or italic, and on `Text` after `bold()`.
- Q16. `bold(false)` against a `Font` that is bold by itself (`headline`, `.body.bold()`).
- Q17. Equality and hashing: `custom` with equal and different name, size and `relativeTo:`; `custom(_:size:)`
  against `relativeTo: .body`; `system(size:)` with `weight: nil` against `.regular` and `design: nil` against
  `.default`; `italic()` and `monospacedDigit()` applied in either order.
- Q18. `Font.TextStyle.allCases` with its order, recorded whole.

Baselines

- Q19. `HStack(alignment: .firstTextBaseline, spacing: 0)` of two texts of different fonts, one a test font:
  frames and stack size. Candidates for the guide: the ascender below the top, or that value rounded to the pixel
  or the point. Sizes whose ascender is no whole number of pixels tell them apart.
- Q20. The same with texts of two and three lines and `lastTextBaseline`, and a text with `\n`: the guide of
  line n at n-1 line heights plus the ascender, or another value.
- Q21. A text beside a color or shape with `frame(height:)`, beside a `Spacer`, and beside an `Image`: bottom at
  the baseline (D11), and the stack's height where the color then reaches above or below the texts.
- Q22. A stack of only views without text: the same as `bottom`.
- Q23. Containers as children: padding, `frame(height:)`, `background`, a `VStack` of two texts (first and last
  baseline), a nested `HStack` with `center` alignment of two texts, a `ZStack` of two texts.
- Q24. A custom face with a line gap (Liberation Sans) against BIZ UDGothic.
- Q25. `ZStack` with `leadingFirstTextBaseline` and `trailingLastTextBaseline`.
- Q26. A proposed height smaller than the aligned children need, and a child that wraps.

## Compilation

Every declared member is named by a compile probe. `Text.italic()` and `Text.italic(_:)` stand beside
`View.italic(_:)` with a default argument; calls with and without the argument on a `Text` must give a `Text`.
