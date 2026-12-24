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

## Names

- A name without an icon traps (`docs/known-gaps/UIKit/UIImage.md` lists those of the apps).
- A well-formed name that no recording knows traps, where Apple may give nil. The golden of
  `lookup_made_up` records nil for such a name, and no rule gives it.

## Public probes left failing

- `lookup_made_up`: the made-up name of "Names" above.
- `default_backing`: reads `UIImage.ciImage`, of the type `CIImage` of the module CoreImage, which
  the target lacks. It also records the pixel size of Apple's drawing, which is not reproduced.
- `view_baseline_anchors`: names `NSLayoutConstraint` and the layout anchors
  (`UIKit/LayoutConstraints`), which the target does not declare yet.
- `view_preferred_text_style_category`: names `UIView.traitOverrides`
  (`UIKit/UITraitCollection`), whose type the target does not declare yet.

## Drawing and members outside the area

- Apple's drawing: Nashi draws similar icons (PROMPT.md §2.2 item 10, ADR-0299). The pixel size of a
  symbol's backing image is that of Apple's drawing and is not reproduced.
- Several layers (hierarchical, palette, multicolor drawing): the icons have one layer.
- `SymbolColorRenderingMode`, `SymbolVariableValueMode`: only declarations are documented.
- Variable values (`init(systemName:variableValue:configuration:)`,
  `init(named:in:variableValue:configuration:)`), symbol image sets of the app's catalog, the
  standard images `UIImage.add` and its siblings, `UITraitCollection.imageConfiguration`,
  `UIImage.traitCollection`, and the symbol effects of `UIImageView`.

## Unverified

- The points of the memo's "Unspecified: confirm with a probe".
