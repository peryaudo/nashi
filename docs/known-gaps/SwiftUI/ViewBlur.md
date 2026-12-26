<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ViewBlur

The behavior this area covers is in [the memo](../../spec/SwiftUI/ViewBlur.md).

## Differences in single pixels

PROMPT.md §7.6, "Single pixels in a line of an app". The nine pixel profiles of `SwiftUI/EnvironmentTraits` stay failing; the values are in
[that area's gaps file](EnvironmentTraits.md#oracle-comparison).

Ten probes of this area stay failing. Their pictures of one pixel per point are resampled from the screen by the oracle, which the target does not do (as for
[Gradients](Gradients.md) and [OverlaysAndBackgrounds](OverlaysAndBackgrounds.md), for every view). The largest difference of each, in levels of 255:

| Probes under `ViewBlur/` | Largest difference | Where |
| --- | --- | --- |
| `shape_radii_opaque`, `image_radii`, `blur_around_blur`, `rotation_inside_and_around`, `clip_inside_and_around` (opaque) | 36 | the alpha of the first pixel inside an opaque blur's cut |
| `negative_infinite_radius`, `opaque_negative_infinite_radius` | 36 | the same edge of the unblurred rectangle: (197, 99, 21, 219) there, the fill (229, 115, 25, 255) on the target |
| `opacity_inside_and_around` | 18 | the same edge at half opacity |
| `clip_inside_and_around` (transparent) | 20 | the edge of a clip around a blur |
| `text_radii` | 12 | a faint opaque text of radius 60, darker on the target; 8 at radius 3 |
| `shape_radii_transparent`, `image_radii`, `blur_around_blur`, `opacity_inside_and_around`, `rotation_inside_and_around` (transparent) | 4 | along the profile |

The colors away from an edge agree. Of the rows of `Tests/BlurApp` (`recorded-launch.json`), at three pixels to the point: shapes, images, clips, rotations,
opacity and nested blurs differ by at most 4. The text rows differ because the substitute for the system font places its glyphs elsewhere (by up to 127
transparent; an opaque one is solid at a column where the oracle's is clear).

## A tap beside a blurred button

The oracle's button takes a tap 6 points left of its frame (`button-halo`: the count goes to 2). The target's does not. A tap at the same place on the same button
without the blur would tell a blur's reach from the tolerance of a touch. That is open, not verified against the oracle: a probe cannot send a touch, and the
recorded scenario taps no unblurred button.

## An opaque blur around a scale

Open, not verified against the oracle. The target cuts an opaque blur at the bounds before a `scaleEffect` inside it, as before a rotation; no recording has a scale
there, and the goal's twelve probes are used up. One row through a filled 100 by 60 rectangle under `scaleEffect(1.5)` and under `scaleEffect(0.5)`, then
`blur(radius: 10, opaque: true)`, would show whether the cut takes the bounds before or after the scale.

## Not covered

- An effect other than a blur around a navigation or tab view that stays in the hosting view, or a blur with such an effect inside or around it: the effect traps
  with its name.
- A view that stays in the hosting view is blurred apart from what is drawn beside it under the same blur.
- An opaque blur cuts each part to its layer's bounds, so a control that reaches past its slot is cut there.
- Under a rotation or a scale with unequal factors, the deviation is taken along the picture's axes.
- A material under a blur sees only what is inside the blur.
- Replaying `recorded-trees.json` on the target times out: the app draws every row of the launch log before it answers, which takes minutes here.
- What the oracle was not asked is under "Not probed" in the memo.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewEngine.swift`:595: Whether a drag that starts on a `Toggle`'s switch inside a `ScrollView`, `List` or `Form` scrolls it, or swipes its row. The hosted switch is now what a hit test finds, and by reading the code the target's scroll view then does not take such a drag.
