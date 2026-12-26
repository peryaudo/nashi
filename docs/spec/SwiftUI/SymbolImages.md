<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/SymbolImages

Spec memo for system symbol images in SwiftUI: `Image(systemName:)` with `imageScale(_:)`,
`font(_:)`, `foregroundStyle(_:)` and `resizable()`, and as the icon of `Label(_:systemImage:)`.
The names, the icons and the per-name sizes are those of
[UIKit/SymbolLookup](../UIKit/SymbolLookup.md) (ADR-0299, ADR-0302). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/Image.md).

State (2026-12-23): the oracle has recorded the area's probes. Documented behavior is followed by
the recorded answers, then what is still not probed. Golden ids are those of
`conformance/goldens/SwiftUI/SymbolImages/<id>.json`.

## Sources

Read 2026-12-23 on developer.apple.com, at most one page per second, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. `S` stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [name] | S/image/init(systemname:) |
| [var] | S/image/init(systemname:variablevalue:) |
| [scale] | S/view/imagescale(_:), S/image/scale and its cases, S/environmentvalues/imagescale |
| [resize] | S/image/resizable(capinsets:resizingmode:) |
| [fit] | S/fitting-images-into-available-space |
| [render] | S/image/renderingmode(_:) |
| [font] | S/view/font(_:) |
| [fg] | S/view/foregroundstyle(_:) |
| [label] | S/label |
| [init] | S/label/init(_:systemimage:) and its two other overloads, S/label/init(title:icon:) |

## Documented behavior

- D1. `Image(systemName:)` makes the image of a system symbol by its name. A symbol of the app's
  asset catalog uses another initializer. The page says nothing of a name no symbol has. [name]
- D2. `Image(systemName:variableValue:)` (iOS 16) takes an optional value that the drawing of
  some symbols represents. [var]
- D3. `imageScale(_:)` sets one of `small`, `medium` and `large` for the images inside a view;
  it scales vector images relative to text. The same value is the environment's `imageScale`.
  No page read names the default. [scale]
- D4. `font(_:)` sets the default font of the view's environment; the innermost setting wins for
  text. The page speaks of text only. [font]
- D5. `foregroundStyle(_:)` styles foreground content, template images and symbols included.
  A hierarchical style such as `secondary` modifies the current style rather than replacing it,
  and without one the default foreground style is used; a label takes it too. [fg]
- D6. `resizable(capInsets:resizingMode:)` lets an image take the size offered to it, stretching
  each axis independently by default; `tile` repeats it instead. `aspectRatio(_:contentMode:)`
  keeps the proportions. [resize] [fit]
- D7. A symbol's `original` rendering mode can show distinct colors in parts of some symbols, and
  `template` colors all of it with the foreground color; a symbol without a set style is black in
  light mode and white in dark mode. [render]
- D8. `Label` (iOS 14) is a view of a title and an icon. `Label(_:systemImage:)` takes a
  localized key, a string, or (iOS 16) a localized string resource for the title, and the name of
  a system symbol for the icon; its title is a `Text` and its icon an `Image`. [label] [init]
- D9. A label's appearance comes from its label style; the default one resolves by context, and
  some containers show the icon or the title alone. [label]

## Nashi's choices

- The drawing is that of the icon `SystemIconTable` gives for the name and is never probed
  (ADR-0299). Color follows the foreground style.
- Names answer as in `UIKit/SymbolLookup`, "Nashi's icons": a name the table lacks traps with the
  name; the empty name and a name differing from a symbol's in case or outer space are the names
  the oracle records as absent for UIKit (`lookup_empty`, `lookup_capital`,
  `lookup_trailing_space` there), which SwiftUI answers as this area records; a well-formed name
  that no recording knows traps. So the probe of "a name Apple does not have" has to use one of
  the former.

## Recorded answers

"UIKit size" is that of `UIImage(systemName:withConfiguration:)` in `UIKit/SymbolLookup`.

- U1. A plain symbol's frame is the UIKit size with the left and right alignment rect insets taken
  off the width; the height keeps the top and bottom insets (`plain_frames_against_uikit`,
  `table_frames_00` to `_09` for every name of the table). A larger or smaller proposal does not
  change it (`frame_under_small_and_large_offers`).
- U2. The size is that of the font's point size and weight: text styles, `.system(size:weight:)`
  and `font(nil)` (body) (`font_text_styles_wide`, `_tall`, `font_on_container`,
  `font_nil_and_inner_over_outer`); a custom face gives its point size at regular weight
  (`font_custom_face`). `Font.bold()` and `weight(_:)` change it (`font_bold_modifiers`).
  `View.fontWeight(_:)` and `View.bold()` do too (`font_view_weight_modifier`).
- U3. The default image scale is medium, the innermost setting wins and a bitmap ignores it
  (`environment_image_scale_default`, `_modifier`, `image_scale_cases_wide`,
  `image_scale_inner_over_outer`, `image_scale_on_bitmap`).
- U4. A text style follows the size category and `.system(size:)` does not
  (`size_category_small_category`, `size_category_accessibility_category`).
- U6. A stack puts 0 points above and below a symbol and 8 beside it
  (`vstack_spacing_symbol_text`, `stack_spacing_two_symbols`, `hstack_spacing_symbol_text`,
  `hstack_spacing_text_symbol`).
- U7. A plain symbol has the label color of the scheme; a foreground color applies, the innermost
  first; `.secondary` under red is red at half its opacity; in an enabled button the symbol has the
  tint and in a disabled one the tertiary label color; `tint` alone changes nothing (`color_*`).
- U8. A resizable symbol takes the size offered in both dimensions, with cap insets and `tile`
  too, and `font` or `imageScale` do not change that (`resizable_fixed_frame`,
  `resizable_cap_insets_and_tile`, `resizable_font_and_scale_in_frame`). Its natural size is
  smaller than the plain one by an amount that differs between names (`resizable_aspect_fit`,
  `_fill`, `resizable_fixed_size`, and the whole table in `natural_size_*`, below).
- U9. A name UIKit answers nil for is a view of no size that a stack still spaces as a child; a
  resizable one takes the offer; a label keeps the 8 points before its title (`absent_name_*`).
- U10. A label is the icon, 8 points and the title, with no reserved icon width; the title is
  offered the rest of the width; it is as high as the title and what the icon stands out above it
  (`label_parts_frames`, `label_icon_widths`, `label_font_sizes`, `label_image_scale`,
  `label_wrapping_title`). Its vertical spacing is the title's (`label_default_stack_spacing`,
  `label_vstack_default_spacing`).
- U11. In a list row the title starts 40 points after the icon's column begins, the label is as
  high as its title and the icon has the accent color (`label_in_list_row`). A navigation bar item
  shows the icon alone at the large scale (`label_in_toolbar_item`).
- U12. The three title forms give the same frames; a literal is a key, whose Markdown is applied,
  and a `String` is verbatim (`label_title_forms`, `label_title_key_against_string`,
  `label_title_markdown_key`).
- U13. None of the views of `accessibility_symbol_images` gave an element.
- U14. Symbol images are equal when name and variable value agree and both are resizable or not;
  one never equals `Image(uiImage:)` (`image_equality`).
- U15. `variableValue` does not change the frame (`variable_value_frames`).

- U16. A symbol's first and last baseline are the UIKit one; a label has the topmost first and the
  bottommost last baseline of its two parts (`first_baseline_tall_symbol`,
  `first_baseline_flat_symbol`, `last_baseline_large_symbol`, `label_first_baseline_row`).

## Nashi's choices beyond the recordings

- The icon stands on the title's first baseline: its own baseline is the UIKit one.
- In a list the icon is centered in the first 28 of the column's 40 points.
- The variable value changes nothing in the drawing.
- The icon's curves are drawn as chords within a tenth of a pixel.
- A resizable symbol drawn whole and stretched shows the part of its image that the natural size takes
  in the middle of it over the frame (ADR-0367), with the icon drawn at the frame's own pixels.
  `drawn_box_resizable_frames` records a square and `heart.fill` filling their frames to about a point,
  and `bell.badge` falling short of the width. With cap insets or `tile`, the whole image is drawn over
  the frame.
- Outside the closed domain the natural size follows the size rule of `UIKit/SymbolLookup`.

## A symbol in a navigation bar item

A plain `Image` in a toolbar `Button` is trash-sized 24.333333 by 28 and under an explicit medium
scale 19.333333 by 21.666667 (`toolbar_button_image_size`, `_explicit_scale`): the recorded UIKit
sizes at 17 points and medium weight, large and medium scale. So a bar item's symbol has medium
weight and, without an `imageScale`, the large scale. Its darkest point is black
(`toolbar_button_image_color`), that of a toolbar `Label`'s icon (25, 25, 25)
(`toolbar_label_icon_color`). Its place in the bar belongs to `SwiftUI/NavigationStack`.

In the dark style both have (243, 243, 243) as their brightest point
(`toolbar_button_image_color_dark`, `toolbar_label_icon_color_dark`). Under `.tint(.green)` on the
button both take the tint: (51, 198, 88) in light and (57, 219, 97) in dark
(`toolbar_button_image_color_tinted`, `_dark_tinted`, `toolbar_label_icon_color_tinted`,
`_dark_tinted`). In a dark bar `.red` is (255, 76, 79) and `.blue` (10, 155, 255)
(`toolbar_tint_red_dark`, `_blue_dark`): each system color is about 10 of 255 brighter in each
channel than its dark value. Colors that are the same in both styles keep their value at the
symbol's middle: a mid gray, white and (153, 89, 38), dark and light, and black too (`toolbar_tint_gray_dark`, `_white_dark`,
`_custom_dark`, `_custom_light`, `_black_dark`). Under black the pixel furthest from the dark bar is
(56, 56, 56), which is not the symbol's ink but the bar's own drawing around it
(`SwiftUI/NavigationStack`), so `toolbar_tint_black_dark` records the middle alone.

Nashi's choices, not recorded: orange and a color of the app's that differs between the styles are
brightened as red, green and blue are; a font set in the bar replaces the medium weight; a sheet
attached to a bar item has none of the bar's defaults.

## Not probed

- `italic()` and `monospacedDigit()` around a symbol (Nashi: no effect; both are documented for
  text).
- `bold()` and `fontWeight(_:)` set on the same view (Nashi: the nearer decides), and
  `fontWeight(nil)` (Nashi: removes a weight set farther out, as documented).
- The baseline of a resizable symbol (Nashi traps) and of a name without a symbol (Nashi: the
  bottom).

- Spacing beside a symbol in a `VStack` when the text comes first, and with a bitmap image.
- A label in a list section header.
- `.secondary` of a `HierarchicalShapeStyle` below the second level, and the color of an icon in a
  disabled list row.

## Natural size of a resizable symbol: recorded whole

The natural size of `Image(systemName:).resizable()`, its size when neither axis is offered one, is
smaller than the plain frame by an amount of its own for each name (`resizable_fixed_size`: `trash`
is 16.333333 by 18.666668, its plain frame 19 by 20.666667), and `resizable_aspect_fit` and `_fill`
keep its proportions. UIKit's size, insets and baseline do not give it, so it is one datum per name
and configuration. The public probes `natural_size_*` record it, as `[width, height]`, for every name
of the table of `UIKit/SymbolLookup` over that memo's closed domain of point sizes, weights and
scales, asked through `.font(.system(size:weight:))`, `imageScale` and `resizable().fixedSize()`:

| Probes | Configurations of one row, in order |
|---|---|
| `natural_size_default_*` | no font, medium |
| `natural_size_integer_*` | regular, medium, each whole point size 8 to 100 |
| `natural_size_styles_*` | 11, 12, 13, 15, 16, 17, 20, 22, 28, 34; regular, semibold, bold; small, medium, large; without regular medium |
| `natural_size_weights_*` | 17 and 100; the nine weights; small, medium, large; without those of the two rows above |
| `natural_size_thumb_sparkle` | the whole domain, for `sparkle`, `arrow.clockwise.circle.fill`, `text.justify.left`, `hand.thumbsup.fill`, `hand.thumbsdown.fill`; records `point_17`, `point_100`, `style_sizes` (without 17) and `integer_point` for each name, weights outside scales as in `table_thumb_sparkle` |

`UIHostingController.sizeThatFits` of the image with `fixedSize()` answers a length that is not whole
points one pixel more than it is laid out (`UIKit/CommonSymbols/natural_batch_*`;
[CommonSymbols](../UIKit/CommonSymbols.md), "Recorded").

Outside this domain the natural size is as open as the size itself (next section).

## Sizes outside the closed domain

`UIKit/SymbolLookup`, "Sizes on the target", fixes the domain whose sizes are data (ADR-0299) and
computes every other size by its rule, which may be off by pixels (ADR-0300). Fonts reach sizes
outside it: the text styles at other content size categories, and system fonts of other point sizes
or weights. This area records no further UIKit sizes: the point sizes have no documented end, a
wider domain is a change of `UIKit/SymbolLookup`, and the probes that show the difference keep
their goldens and are named in the gaps file (PROMPT.md §7.6, "When no rule explains the
recordings").

## Scope of the implementation

`Image.init(systemName:)`, `View.imageScale(_:)` with `Image.Scale` and the environment value,
`font(_:)`, `foregroundStyle(_:)` and `resizable()` on the symbol, and `Label(_:systemImage:)`
with its default appearance. `Label`'s other initializers, label styles and the rest of the symbol
modifiers are outside (gaps file).
