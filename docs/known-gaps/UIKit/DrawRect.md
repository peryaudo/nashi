<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/DrawRect

`make conform FILTER=UIKit/DrawRect` on the target printed
`UIKit/DrawRect: public 466/469 PASS (3 FAIL)`. The three failures are below.

## Rendering a hierarchy draws the root once

`hierarchy_order_render`: with four marked views the oracle records the calls `[0, 0, 1, 3, 2]`,
the root twice; the target gives `[0, 1, 3, 2]`. One view alone is drawn once (`render_twice`),
and no golden says what draws the root again.

## A second fill after a uniform first drawing

`repaint_smaller_false_false` and `repaint_uniform_offset_no_render_false_false` (not opaque, not
clearing, the first drawing one color, no rendering between the two drawings): the oracle shows
the second fill's color at every sample inside the view, also outside the rectangle filled the
second time. The target shows the green parent there, as the oracle does when the first drawing
has four colors (`repaint_pattern_no_render_false_false`) or was rendered in between
(`repaint_uniform_offset_false_false`). How the oracle's backing store comes to hold one color is
not established.

## Open: no golden

These need a new probe; the target's behavior is in the memo under "Not probed".

- Hidden or transparent views during a shown window's cycle.
- Two shown windows with marked views, and the order between them.
- An unnamed `ContentMode` value assigned in a mode other than `scaleToFill`.
- `contentScaleFactor` of a view without `draw(_:)` in a window: reading it traps unless it was
  assigned.
- A `UILabel` subclass that overrides `draw(_:)`: displaying it traps.
- The drawing properties of a framework view's subclass (`isOpaque`, `contentMode`,
  `clearsContextBeforeDrawing`, `contentScaleFactor`): reading or setting them traps, also when it
  overrides `draw(_:)`.
- A background color under content that does not cover the bounds after a resize.
- A redraw that only clears, and a redraw that draws nothing over a background color.
- A second drawing of an opaque view with a background color, without rendering between.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIView.swift`:991: `UIView.contentScaleFactor` of a plain view without `draw(_:)` after it was in a window and removed, with no scale assigned: the target gives 1; not observed.
- Review finding open, not verified against the oracle: `Sources/UIKit/UIView.swift`:390: addSubview moving a still-marked drawing view from a hidden or zero-alpha container to a visible one in the same shown window: the target runs no drawing cycle for it; not verified against the oracle.
- Review finding open, not verified against the oracle: `Sources/QuartzCore/CALayer.swift`:889: layer.contents assigned by app code on a drawing view with a background color, after it has drawn: the target's render(in:) omits the background color under the assigned image; not verified against the oracle.
