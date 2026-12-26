<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ViewBlur

Spec memo for what `View.blur(radius:opaque:)` draws. Its layout and updates are in [Controls](Controls.md) (B1–B4) and [Appearance](Appearance.md), the recorded
pixel profiles in [EnvironmentTraits](EnvironmentTraits.md) (B6–B8), the other effects of a layer in [ViewEffects](ViewEffects.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/ViewBlur.md).

## Sources

- [blur] https://developer.apple.com/documentation/swiftui/view/blur(radius:opaque:), read for EnvironmentTraits: a Gaussian blur of the view's rendering, more
  diffuse with a larger radius; `opaque`, false by default, says whether the renderer permits transparency in what it puts out.

## Recorded so far

- The layout, the frames and the `body` counts are those without the blur (`SwiftUI/Appearance/blur_layout`, `SwiftUI/Controls/blur_group_children`,
  `SwiftUI/EnvironmentTraits/blur_update_positive`).
- A transparent blur's profile across an edge is near that of a Gaussian whose standard deviation is the radius in points
  (`SwiftUI/EnvironmentTraits/blur_profile_10_transparent`). An opaque blur of a filled square has an edge that does not widen with the radius
  (`blur_profile_1_opaque` to `blur_profile_10_opaque`).

## Drawing

The modified view is drawn into a group of its own, as for the other effects, and the group's layer carries the blur among its effects, in the order the
modifiers are written. A view that stays in the hosting view (a navigation view, a toolbar's bottom bar) is blurred by itself. The group is drawn, without the
clips around it, into a bitmap with the picture's own pixels, so a clip around the blur cuts the blurred result. Content beyond the picture reaches into it as far
as three box passes carry it, at most the picture's own size. The radius is in points and scales with the transform. A radius of 0, a negative one and a
non-finite one draw the view unblurred. An opaque blur takes half the radius and spreads past the edge as a transparent one does. A change of the radius under an
animation is shown part of the way, as an opacity's is.

The filter is the one of `View.shadow`: the sampled Gaussian, cut off at three standard deviations, the edges held. A deviation of 8 pixels or more is filtered on
cells of a whole number of pixels, at least four to the deviation, and interpolated back. A `Canvas` filters with three box blurs
([Canvas](Canvas.md#drawing)): its recordings and those of a view's shadow are not explained by one filter.

## Cost

A screenshot of a whole screen of twelve rows under `blur(radius: 60)` takes at most twice the processor time of the screen without the blur. Measured on the full
build (`NASHI_BUILD_KIND=full`), in the app's process, the two screens in turn, the smallest of six runs each: 0.95 s without and 1.69 s with the blur, 1.8 times,
at a load of 55 to 65 on 32 cores. The work build is compiled without optimization and says nothing about time.

## Not probed

Each takes the behavior above. `Tests/BlurApp` asks the oracle for these; its recordings are not read yet.

- What `opaque` does to content that is not opaque (a text), and where the soft edge of an opaque blur lies: samples at whole pixels across an edge.
- A negative, NaN or infinite radius.
- Whether a view of several parts is blurred as one or part by part: two translucent rectangles that overlap, under one blur.
- Blur against a clip, an opacity, a rotation and another blur, in both orders.
- Whether a blurred control takes a tap beside its frame, where it is drawn.
