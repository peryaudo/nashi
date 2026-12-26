<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ViewBlur

The behavior this area covers is in [the memo](../../spec/SwiftUI/ViewBlur.md).

## Differences in single pixels

PROMPT.md §7.6, "Single pixels in a line of an app". The nine pixel profiles of `SwiftUI/EnvironmentTraits` stay failing; the values are in
[that area's gaps file](EnvironmentTraits.md#oracle-comparison).

`ViewBlur/negative_infinite_radius` and `ViewBlur/opaque_negative_infinite_radius` stay failing at the left edge of the unblurred rectangle. Their
`drawHierarchy` picture of one pixel per point is resampled from the screen: the oracle records (5, 3, 1, 6), (197, 99, 21, 219) and (233, 117, 25, 255) at
columns 109 to 111, where the target gives a clear pixel and then the fill (229, 115, 25, 255), 36 levels of alpha at most. The resampling is that of
[Gradients](Gradients.md) and [OverlaysAndBackgrounds](OverlaysAndBackgrounds.md), for every view.

Of the rows of `Tests/BlurApp` (`recorded-launch.json`), in levels of 255: shapes, images, clips, rotations, opacity and nested blurs differ by at most 4. The
text rows differ because the substitute for the system font places its glyphs elsewhere (by up to 127 transparent; an opaque one is solid at a column where the
oracle's is clear). A faint opaque text of radius 60 is up to 20 levels darker than the oracle's color.

## A tap beside a blurred button

The oracle's button takes a tap 6 points left of its frame (`button-halo`: the count goes to 2). The target's does not. A tap at the same place on the same button
without the blur would tell a blur's reach from the tolerance of a touch. That is open, not verified against the oracle: a probe cannot send a touch, and the
recorded scenario taps no unblurred button.

## Not covered

- An effect other than a blur around a navigation or tab view that stays in the hosting view, or a blur with such an effect inside or around it: the effect traps
  with its name.
- A view that stays in the hosting view is blurred apart from what is drawn beside it under the same blur.
- An opaque blur cuts each part to its layer's bounds, so a control that reaches past its slot is cut there.
- Under a rotation or a scale with unequal factors, the deviation is taken along the picture's axes.
- A material under a blur sees only what is inside the blur.
- Replaying `recorded-trees.json` on the target times out: the app draws every row of the launch log before it answers, which takes minutes here.
- What the oracle was not asked is under "Not probed" in the memo.
