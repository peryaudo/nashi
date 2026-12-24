<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/SymbolImages

Spec memo for system symbol images in SwiftUI: `Image(systemName:)` with `imageScale(_:)`,
`font(_:)`, `foregroundStyle(_:)` and `resizable()`, and as the icon of `Label(_:systemImage:)`.
The names, the icons and the per-name sizes are those of
[UIKit/SymbolLookup](../UIKit/SymbolLookup.md) (ADR-0299, ADR-0302). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/Image.md).

State (2026-12-23): written from documentation. The oracle has not run for this area, so nothing
below "Unspecified" records an observation of SwiftUI.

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

## Sizes: what must be recorded whole

A symbol's size is one datum per name, configuration and no rule of the icon. `UIKit/SymbolLookup`
records that domain whole for UIKit. SwiftUI may take that data as it is (U1, U2), in which case
this area records only which configuration SwiftUI asks for; if instead its frames differ from
UIKit's sizes by amounts that no rule gives from them, the frames have to be recorded for every
name of `SystemIconTable` under each configuration in scope.

## Unspecified: confirm with a probe

Frames are global frames of the view. "UIKit size" is that of `UIImage(systemName:withConfiguration:)`
in `UIKit/SymbolLookup`, with its alignment rect insets. Use names whose width and height and
whose top and bottom insets differ (for example wide, tall and flat symbols), so that the answers
can be told apart.

- U1. Frame of a plain `Image(systemName:)`: the UIKit size, the size less the alignment insets,
  a box of the text line height, or another; and whether it follows the proposal (in a small and
  in a large frame).
- U2. Effect of `font`: each text style, `.system(size:)` with and without weight, a custom font,
  `font(nil)`. Does the frame equal the UIKit size of the text-style configuration, or of the point
  size and weight, or neither; does `Font.weight`, `bold()` or `fontWeight` count.
- U3. Default `imageScale`: medium or large (compare plain frames with the three explicit ones and
  read `EnvironmentValues.imageScale`); inner against outer `imageScale`; its effect on a bitmap
  image.
- U4. Sizes at another content size category (a text style and a fixed system size).
- U5. Baseline: in a row that aligns on the first text baseline, a symbol beside a text: the
  offset of each frame, against the UIKit baseline offset.
- U6. Default spacing of `HStack` and `VStack` between a symbol and a `Text`, and between two
  symbols.
- U7. Color by the darkest point: plain in light and dark; `foregroundStyle` of a color on the
  image and on a container; inner against outer; `.secondary`; inside a `Button` and under
  `tint`; a disabled view.
- U8. `resizable()`: frame in a fixed frame of another proportion, under `fixedSize()`, with
  `aspectRatio(contentMode:)` fit and fill (the ratio being that of the UIKit size or of the
  alignment rect), with cap insets and `tile`; whether `font` or `imageScale` still change the
  natural size.
- U9. A name UIKit answers nil for (`""`, `Trash`, `trash `): the frame (zero, the proposal,
  another), its neighbors in a stack, the space beside it, and that the process goes on; the same
  as the icon of a `Label`, and with `resizable()`.
- U10. `Label(_:systemImage:)` in a stack: frames of the label, the icon and the title; spacing;
  whether icons of different widths take one reserved width; vertical alignment of the icon
  against a one-line and a wrapping title; effect of `font`, `imageScale` and `foregroundStyle` on
  both parts.
- U11. The default label style in a `List` row, a `Button` and a navigation bar item: which parts
  appear and where.
- U12. The three title forms give the same frames; a key is localized and a `String` is not.
- U13. Snapshot and accessibility entries of a symbol image and of a label (whether the symbol is
  an element and which label it gets).
- U14. `==` of images: the same name twice; two names; `variableValue: nil` against
  `init(systemName:)`; against `Image(uiImage:)` of the UIKit lookup; `resizable()` against not.
- U15. `variableValue` of 0, 0.5, 1, below 0 and above 1: whether the frame changes.

## Scope of the implementation

`Image.init(systemName:)`, `View.imageScale(_:)` with `Image.Scale` and the environment value,
`font(_:)`, `foregroundStyle(_:)` and `resizable()` on the symbol, and `Label(_:systemImage:)`
with its default appearance. `Label`'s other initializers, label styles and the rest of the symbol
modifiers are outside (gaps file).
