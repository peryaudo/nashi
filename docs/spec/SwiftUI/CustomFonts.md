<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/CustomFonts

Spec memo for `Font.custom`, `Font.TextStyle`, `Font.system`, `bold()`, `italic()`, `monospacedDigit()` and the
alignment of a stack by first and last text baseline. `Text`, the text styles and `bold()` on `Text` are in
[Text](Text.md), the app's fonts in [AppFonts](../UIKit/AppFonts.md), the metrics of the system font and its
variants in [UIFontTextStyles](../UIKit/UIFontTextStyles.md), content size categories in
[UIFontMetrics](../UIKit/UIFontMetrics.md), and stacks in [Layout](Layout.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/CustomFonts.md).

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

## Observed

Probes are named without `SwiftUI/CustomFonts/`; those starting `fonts_` are under `SwiftUI/SystemFont/`.

Scaling

- O1 (Q1, Q4). `custom(_:size:)` shows the face at the point size of `UIFontMetrics(forTextStyle:).scaledFont(for:)`,
  the scaled value rounded to a whole number, also at `large`: 16.5 is shown at 17, 0.5 at 1
  (`custom_scaling_across_categories`, `custom_scaling_odd_sizes`, `custom_positive_size_boundaries`).
- O2 (Q2). `relativeTo:` scales as that style's metrics do, and `custom(_:size:)` as `.body`
  (`custom_relative_styles`, `custom_relative_body_against_plain`).
- O3 (Q3). `fixedSize:` and `system(size:)` do not scale (`custom_fixed_size_categories`,
  `fonts_sizes_under_categories`).

Names and faces

- O4 (Q5). A family name, a full name and a PostScript name find the face, in any case of letters
  (`custom_names_of_faces`, `custom_names_with_other_case`).
- O5 (Q6). On a custom face, weights `medium` to `black` take the registered bold face and `ultraLight` to `regular`
  the regular one, from either face of the family (`custom_weights_from_regular_face`,
  `custom_weights_from_bold_face`).
- O6 (Q7 to Q9). `bold()` takes the bold face if one is registered and otherwise changes nothing; `italic()` without
  an italic face and `monospacedDigit()` change nothing (`custom_bold_with_bold_face`,
  `custom_bold_without_bold_face`, `custom_italic_without_italic_face`, `custom_digits_proportional_face`).

Modifiers and values

- O7 (Q15, Q16). On one `Text`, the first of `bold`/`fontWeight` wins, as does the first of `italic`. A `Text`'s own
  setting wins over a view's, an inner view over an outer one, and `bold(false)` leaves a font that is bold by itself
  (`custom_bold_and_weight_order`, `custom_inner_and_outer_bold`, `custom_bold_off_against_bold_font`,
  `fonts_bold_off_on_emphasized_styles`, `fonts_view_modifiers_against_text`). Of a `Font`'s `bold()` and
  `weight(_:)`, the last wins (`custom_bold_and_weight_order`).
- O8 (Q17). A `Font` equals another made from the same arguments by the same modifiers in the same order:
  `weight: nil` is not `.regular`, `design: nil` is not `.default`, and `italic()` twice is not once.
  `custom(_:size:)` equals `relativeTo: .body` (`custom_font_equality`, `system_font_value_equality`).
- O9 (Q18). `allCases` lists the styles in the order of D10's declaration (`text_style_all_cases`).

Baselines

- O10 (Q19, Q20). A text's first baseline is the face's ascender rounded to the nearest pixel. Line `n` starts at
  `n-1` line heights rounded up to a pixel, and `n` lines are as high as `n` line heights rounded up
  (`baseline_first_two_faces`, `baseline_first_fractional_ascenders`, `baseline_first_of_broken_lines`,
  `baseline_last_of_broken_lines`, `baseline_with_line_gap_face`).
- O11 (Q21, Q22). A view without text is aligned by its bottom, and the stack is as high as the views so placed
  (`baseline_beside_short_shapes`, `baseline_beside_tall_shapes`, `baseline_beside_image_and_spacer`,
  `baseline_stack_without_text`).
- O12 (Q23, Q25). A container has the topmost first and the bottommost last baseline of its children that have one,
  through padding, frames and backgrounds; a `ZStack` aligned by a baseline places its children the same way
  (`baseline_of_column_child`, `baseline_of_centered_row_child`, `baseline_of_layered_child`,
  `baseline_through_padding_frame_background`, `baseline_layers_of_two_texts`, `baseline_layers_of_broken_lines`,
  `baseline_layers_with_shape`).
- O13 (Q26). A text cut by a proposed height ends in an ellipsis, and the stack keeps its own height
  (`baseline_under_small_proposal`, `baseline_with_wrapping_child`).

Cut and multi-line text

- O15 (Q27). The last line shown of a cut text takes the rest of its paragraph from where the line starts, cut at
  any character to end in an ellipsis. A cut text is no wider than its proposal (`wrapped_text_cut_by_height`).
- O16 (Q28). `n` lines of a text style are one line height and `n-1` times the style's line height with leading,
  rounded up to a pixel; of `system(size:)`, `n` line heights rounded up once (`fonts_heights_of_explicit_lines`).

System font

- O14 (Q10 to Q14). The oracle's nine weights have nine widths, its digits are proportional and its italic is wider
  than the upright (`fonts_nine_weights`, `fonts_fixed_digits_sized`, `fonts_italic_forms`). The setting's faces
  cannot show these ([gaps](../../known-gaps/SwiftUI/SystemFont.md)). All four designs have the default's line
  height, and only the monospaced one gives `i` and `W` one width (`fonts_four_designs`).

## Not probed

- Which of several bold faces of a family a weight takes (Nashi: the first by PostScript name).
- Italic faces of a custom family; `fontWeight(_:)` after `bold(false)` on a `Text` (Nashi: the weight applies).
- A scaled size that rounds to zero; zero, negative and non-finite sizes (`custom(_:size:)` and `relativeTo:` trap,
  as `system(size:)` does).
- The baselines of controls, lists and hosted UIKit views: the text and field, toggle or picker of an `HStack`
  aligned by each baseline, frames recorded. Nashi traps rather than take them for views without text (D11).
  A `Slider` and a `UIViewRepresentable` label are alike unprobed. Controls are beside the item's goal, which is
  about text in the test fonts, and its 60 public probes are all in use, so a later item has to ask.
- The leading of a text style whose font takes another weight (Nashi keeps the style's).
- Baselines of the further lines of a text style (Nashi: O10 with the step of O16).

## Compilation

Every declared member is named by a compile probe. `Text.italic()` and `Text.italic(_:)` stand beside
`View.italic(_:)` with a default argument; calls with and without the argument on a `Text` must give a `Text`.
