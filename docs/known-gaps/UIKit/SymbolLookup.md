<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/SymbolLookup

What the memo `docs/spec/UIKit/SymbolLookup.md` leaves open or outside this area.

## Sizes that are not exact

Size, `alignmentRectInsets` and baseline are recorded on the memo's closed domain only. Every other
size is open: it is computed by a straight line between the recorded sizes of the name, with no
fitted data behind it, and may differ from iOS by pixels, more the farther from a recorded size.

- Point sizes that are not whole, below 8 or above 100 under regular medium.
- Under regular, semibold and bold, every point size other than 11, 12, 13, 15, 16, 17, 20, 22, 28,
  34 and 100 (other than 8 to 100 whole for regular medium); under the other six weights, every point
  size other than 17 and 100.
- Text styles at other content size categories than `large`; fonts whose size or weight fall outside
  the domain.
- Zero, negative or NaN point sizes with a weight or scale given; point sizes above 1e300.

## Drawn size

- The icon fills the recorded box in one direction alone, since it keeps the set's proportions.
- Off the recorded boxes (weights and scales other than regular medium, point sizes other than 17, 34
  and 100) the box follows the natural size and may be off by pixels (ADR-0367).
- The covered share of an icon is near the simulator's over many icons together and differs by icon;
  Apple's ultraLight is lighter than the set's lightest weight (0.112 of the box against 0.168), and
  thin takes that weight too.

## Names

- A name the simulator gives an image for, with no icon (`docs/known-gaps/UIKit/UIImage.md` lists
  those of the apps) or outside the table, gives an image; its size and drawing trap with the name.
  Every name of the table has a recorded size (`docs/spec/UIKit/CommonSymbols.md`).
- A well-formed name that no recording knows traps, where Apple may give nil. The golden of
  `lookup_made_up` records nil for such a name, and no rule gives it.

## Natural size of `speaker.wave.3.fill`

Its natural sizes in `SymbolAppSizeData.swift` were asked by `sizeThatFits`, and `sizeThatFits` on the
target answers them as recorded. The laid-out size was not recorded: the target lays out the recorded
value, which is a pixel more than iOS lays out where `sizeThatFits` rounds up
(`docs/spec/UIKit/CommonSymbols.md`). A recording of the laid-out sizes settles it.

## Public probes left failing

- `lookup_made_up`: the made-up name of "Names" above.
- `drawn_box_thumb_sparkle`: the box of the drawn pixels. The oracle records Apple's drawing; the
  target draws the set's icon, which may only be scaled evenly (PROMPT.md §2.2 item 10), so it falls
  short of the box in one direction. At 100 points, simulator and Nashi, in pixels: `sparkle` height
  286 and 258; `text.justify.left` width 296 and 254 (the largest difference, 42); `hand.thumbsup.fill`
  height 300 and 264, and `hand.thumbsdown.fill` alike. `arrow.clockwise.circle.fill` matches. No
  recording settles it.
- `view_baseline_anchors`: names `NSLayoutConstraint` and the layout anchors
  (`UIKit/LayoutConstraints`), which the target does not declare yet.
- `view_preferred_text_style_category`: writes a content size category to `UIView.traitOverrides`, whose type
  declares the interface level alone (`UIKit/ElevatedLevel`).

## Drawing and members outside the area

- Apple's drawing: Nashi draws similar icons (PROMPT.md §2.2 item 10, ADR-0299). The pixel size of a
  symbol's backing image is that of Apple's drawing and is not reproduced.
- Several layers (hierarchical, palette, multicolor drawing): the icons have one layer.
- `SymbolColorRenderingMode`, `SymbolVariableValueMode`: only declarations are documented.
- Variable values (`init(systemName:variableValue:configuration:)`,
  `init(named:in:variableValue:configuration:)`), symbol image sets of the app's catalog, the
  standard images `UIImage.add` and its siblings, `UITraitCollection.imageConfiguration`,
  `UIImage.traitCollection`, and the symbol effects of `UIImageView`.

- `drawAsPattern(in:)` of a template symbol without a tint traps, as for a template bitmap.

## Unverified

- The points of the memo's "Unspecified: confirm with a probe".
- Review finding open, not verified against the oracle: `Sources/UIKit/UIImage.swift`:352: A dynamic palette or hierarchical color of a symbol image (UIImage.SymbolConfiguration(paletteColors:) or (hierarchicalColor:) with .label) drawn after a change of interface style: Nashi keeps the color resolved at the first render; open, not verified against the oracle.
- Review finding open, not verified against the oracle: `docs/spec/UIKit/SymbolLookup.md`:200: Size, alignmentRectInsets and baselineOffsetFromBottom of UIImage(systemName:withConfiguration:) with init(pointSize:) of 0, a negative value, NaN or infinity and no weight or scale: open, not verified against the oracle by a golden of this area.
