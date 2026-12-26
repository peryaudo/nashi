<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ViewBlur

Spec memo for what `View.blur(radius:opaque:)` draws. Its layout and updates are in [Controls](Controls.md) (B1–B4) and [Appearance](Appearance.md), the recorded
pixel profiles in [EnvironmentTraits](EnvironmentTraits.md) (B6–B8), the other effects of a layer in [ViewEffects](ViewEffects.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/ViewBlur.md).

## Sources

- [blur] https://developer.apple.com/documentation/swiftui/view/blur(radius:opaque:), read for EnvironmentTraits: a Gaussian blur of the view's rendering, more
  diffuse with a larger radius; `opaque`, false by default, says whether the renderer permits transparency in what it puts out.

## Recorded

Probe names are under `SwiftUI/`; `app` is `Tests/BlurApp`, whose `recorded-launch.json` holds the premultiplied pixels of one row at three pixels to the point and
`recorded-trees.json` the accessibility trees between taps.

- O1. The layout, the frames and the `body` counts are those without the blur (`Appearance/blur_layout`, `Controls/blur_group_children`,
  `EnvironmentTraits/blur_update_positive`; app: the button and the switch keep their frames).
- O2. A transparent blur's profile is near that of a Gaussian whose standard deviation is the radius in points (`EnvironmentTraits/blur_profile_10_transparent`,
  `ViewBlur/shape_radii_transparent`, `ViewBlur/image_radii`, `ViewBlur/text_radii`: radii 3, 20 and 60). At the edges of a picture, content that ends there fades
  (app: `blur-whole-window`).
- O3. An opaque blur takes the whole radius as its deviation, takes the color at full alpha and is cut sharp at the bounds of what is drawn
  (`ViewBlur/shape_radii_opaque`: outside them nothing is left but what the capture's resampling gives any edge; app: `shape-*-opaque`, `image-*-opaque`,
  `text-*-opaque`, `blur-offset-inside-opaque`, `blur-whole-window-opaque`). Those bounds are not widened by a transparent blur inside
  (`ViewBlur/blur_around_blur`) and not turned by a rotation inside (`ViewBlur/rotation_inside_and_around`: a rectangle turned by 30 degrees is cut where it
  lay before), and a clip inside narrows them to its shape's bounds (`ViewBlur/clip_inside_and_around`: a circle in a rectangle of 100 by 60).
- O4. An opaque blur acts on each drawn part by itself: two translucent rectangles that overlap come out as two solid ones (app: `pair-10-opaque`). The pixels of a
  transparent blur over the same pair are the same whether the parts are blurred alone or as one (app: `pair-10`).
- O5. A clip around the blur cuts its result and one inside is blurred with the content; an opacity, a rotation and a second blur compose in the order written
  (app: the `blur-*` cases; `ViewBlur/clip_inside_and_around`, `opacity_inside_and_around`, `rotation_inside_and_around`, `blur_around_blur`).
- O6. A radius of 0, a negative one and NaN leave the view as it is (app: `radius-*`), and so does a negative infinite one, with and without `opaque`
  (`ViewBlur/negative_infinite_radius`, `ViewBlur/opaque_negative_infinite_radius`: the fill inside, and at the edge what `drawHierarchy`'s resampling to one pixel per
  point gives, past its color, which a Gaussian cannot). A positive infinite one draws nothing (app: `radius-*` without `opaque`; with it
  `ViewBlur/opaque_infinite_radius`).
- O7. A blurred button and switch take a tap on them. A tap 6 points beside the button's frame reaches it too; no unblurred button was tapped there
  (app: `button-center`, `button-halo`, `switch-center`). A hit test reaches a switch at its center, blurred or not, and not 6 points beside its frame
  (`ViewBlur/blurred_control_frame_and_hit`).

## Drawing

The modified view is drawn into a group of its own, as for the other effects. A transparent blur is an effect of the group's layer, an opaque one of the layer of
each drawn part, in the order the modifiers are written. The bounds it is cut at are the part's layer's, and for a part that is a group (a clip, a rotation, an
inner transparent blur) the union of what the group holds, without the group's turn or scale, within its clip. A view that stays in the hosting view (a navigation view, a toolbar's bottom bar) is blurred by itself.
The layer is drawn, without the clips around it, into a bitmap with the picture's own pixels, so a clip around the blur cuts the blurred result. Content beyond the
picture reaches into it as far as the filter carries it, at most the picture's own size. The radius scales with the transform. An opaque blur fades by the layer's own
opacity after it is made opaque. Under a scale transition the groups in the view are scaled as one. A change of the radius under an animation is
shown part of the way, as an opacity's is.

The filter is the one of `View.shadow`: the sampled Gaussian, cut off at three standard deviations. A deviation of 8 pixels or more is filtered on cells of a whole
number of pixels, at least four to the deviation, and interpolated back. A `Canvas` filters with three box blurs ([Canvas](Canvas.md#drawing)); the shape of the
kernel is to be recorded directly and drawn from one rule by the item `SwiftUI/BlurKernel`.

A switch that a view hosts is what a hit test finds (O7); it handles no touch itself, so touches reach the hosting view as before.

## Cost

A screenshot of a whole screen of twelve rows under `blur(radius: 60)` takes at most twice the processor time of the screen without the blur. Measured on the full
build (`NASHI_BUILD_KIND=full`), in the app's process, the two screens in turn, the smallest of six runs each: 1.38 s without and 2.37 s with the blur, 1.7 times,
at a load of 45 to 155 on 32 cores. The work build is compiled without optimization and says nothing about time.

## Not probed

Each takes the behavior above.

- A transparent blur of parts that do not cover each other whole where their edges are: one blur and a blur of each part differ there.
- A scale inside an opaque blur: the cut takes the bounds before the scale, as before a rotation (a scale of plain color alone moves the color itself, and is cut
  where it is drawn). A filled rectangle of 100 by 60 under `scaleEffect(1.5)` and `scaleEffect(0.5)`, then an opaque blur of radius 10, sampled along the middle
  row, would settle it.
- A tap beside an unblurred button's frame, which would say whether O7's second tap is the blur's doing. A probe cannot send a touch, so it takes a scenario of an
  app.
