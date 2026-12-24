<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/AssetImages

Spec memo for `Image` made from the name of an image set, in the app's bundle or another, with `resizable()`,
`scaledToFit()`, `scaledToFill()`, `aspectRatio(_:contentMode:)`, `renderingMode(_:)` and `interpolation(_:)`.
`Image(uiImage:)`, `resizable()` and `aspectRatio(contentMode:)` are in [Controls](Controls.md); `UIImage`'s lookup by
name is in [UIImage](../UIKit/UIImage.md), "Images of the app's bundle", and the built form of a catalog in
[Resources](../nashi/Resources.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/AssetImages.md).

## Scope

What must match: sizes, frames and sample points (colors of the drawn result at chosen places). At most 50 public
probes. The by-name lookup in the app's bundle is recorded by an app of this item's own.

The code of the area is in `Sources/SwiftUI/AssetImages.swift`; a shared file holds no more than a line that calls it.
Every public probe that passes on main must still pass.

## Sources

Fetched 2026-12-23, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
S stands for `https://developer.apple.com/documentation/swiftui`. The pages may describe a later SDK than the pinned
oracle.

| Tag | Page |
|---|---|
| [Image] | S/image |
| [I.name] | S/image/init(_:bundle:) |
| [render] | S/image/renderingmode(_:) |
| [TRM] [TRM.o] [TRM.t] | S/image/templaterenderingmode, /original, /template |
| [interp] | S/image/interpolation(_:) |
| [Interp] [none] [medium] | S/image/interpolation, /none, /medium |
| [toFit] [toFill] | S/view/scaledtofit(), S/view/scaledtofill() |
| [ratio] [ratio.size] | S/view/aspectratio(_:contentmode:)-6j7xz, S/view/aspectratio(_:contentmode:)-771ow |
| [fit] | S/fitting-images-into-available-space |

`Image.Interpolation.low` and `.high` are named on [Interp]; their pages were not read.

## Documented behavior

### By name

- D1. `Image(name, bundle:)` makes a labeled image. The name is that of the image resource and also the localization
  key of its label [I.name].
- D2. The bundle is searched for the resource and for the label's localization; `nil`, the default, is the main
  bundle [I.name].
- D3. Images come from the asset library or files of the bundle, PNG, JPEG, HEIC and others [Image]. HEIC is outside
  this project's product (PROMPT.md §2.3a).
- D4. An `Image` is resolved only when it is about to be used in an environment [Image].

No page says how a name is matched, which variant is taken, or what a name that finds nothing does.

### Size and scaling

- D5. Without `resizable()` the image is shown at its full size and reaches beyond a smaller frame [fit].
- D6. `resizable()` adjusts the image to the size of the view, larger or smaller, each axis on its own [fit]. With
  `.tile` the image is repeated to fill the space [fit].
- D7. `aspectRatio(ratio, contentMode:)` constrains the view to the ratio of width to height; `nil` keeps the current
  one. A resizable view takes the given ratio [ratio].
- D8. The `CGSize` form does the same with the ratio stated as a size [ratio.size].
- D9. `.fit` scales to the space along one axis and may leave room on the other; `.fill` covers the space, and the
  image then reaches beyond the frame unless the ratios agree. `clipped` cuts that off [fit].
- D10. `scaledToFit()` is the same as `aspectRatio(nil, contentMode: .fit)` and `scaledToFill()` as the same call with
  `.fill` [toFit] [toFill]. Both keep the view's ratio and apply to any view.

### Rendering mode

- D11. `renderingMode(_:)` returns an `Image` [render]. Its argument is optional; no page says what `nil` means.
- D12. `.original` renders the pixels of a bitmap as they are in the source [TRM.o] [render].
- D13. `.template` renders all pixels that are not transparent in the foreground color [TRM.t] [render].

### Interpolation

- D14. `interpolation(_:)` returns an `Image` with the quality level used where the image has to be interpolated, such as
  when scaled [interp] [Interp]. The levels are `none`, `low`, `medium` and `high`; no page says which is the default.
- D15. The type's page speaks of it with `resizable` [Interp]. A small image scaled up with `.none` looks pixelated, with
  `.medium` smoothed; it also applies when scaling down [fit] [none] [medium].

## Declarations

- New on `Image`: `init(_:bundle:)`, `renderingMode(_:)`, `interpolation(_:)`, `TemplateRenderingMode` and
  `Interpolation`. New on `View`: `scaledToFit()`, `scaledToFill()` and `aspectRatio(_:contentMode:)` for a `CGSize`.
  `aspectRatio(_:contentMode:)` for a `CGFloat?`, `resizable` and `ContentMode` were declared before.
- The new entries of `api-docs/SwiftUI.json` are under `SwiftUI/Image` and `SwiftUI/View`, as
  [Controls](Controls.md) does for members of types that are not transcribed whole.

## How to observe

- The probes' host holds no asset catalog. The lookup of an image set is recorded by an app under `Tests/` with its own
  catalog and the request `Tests/app-recordings/SwiftUI_AssetImages.json` (`harness/app-recordings.md`); `nashi build`
  of the same source logs the same lines on the target. All its images are drawn by the app's author, with sides that
  differ and corners of different colors.
- The app logs frames read by a `GeometryReader` and colors read from a drawing of its window made by public API. A
  catalog with a set at one scale and one at three, a template and an original rendering intent, a light and dark pair,
  and a folder with a namespace covers the lookup questions below.
- Public probes can reach the modifiers with images built in code through `Image(uiImage:)`. A bundle other than the
  main one can be a directory the probe writes PNG files into and opens with `Bundle(url:)`; whether that finds them on
  the oracle is A4.
- Compare within one probe: `scaledToFit()` against `aspectRatio(contentMode: .fit)`, one interpolation level against
  another at the same points.

## Recorded answers

For `Image(uiImage:)`, the goldens of `SwiftUI/Controls` record intrinsic size at three scales and two orientations,
resizable sizes, fit and fill frames, a given ratio, an unbounded offer and no UIKit child ([Controls](Controls.md),
"Recorded answers"). Probes of this area need not ask these again. They do not speak of an image made by name.

## Unspecified: confirm with a probe

### Lookup by name

- A1. Whether `Image(name)` finds what `UIImage(named:)` finds ([UIImage](../UIKit/UIImage.md) records that side only):
  a set by name and by `name.png`, a set in a folder with and without a namespace, a loose PNG file, a set and a file of
  one name. Log the frame and a corner color for each.
- A2. The size: pixels over the scale of the variant taken, for a set of one scale (1x only, 2x only) on a screen of
  scale 3, or another size.
- A3. Which appearance and scale follow the view's environment: a light and dark set under `colorScheme(.dark)` on a
  subtree of a light app, against the system's appearance; a set under a changed `displayScale`. The candidates are the
  environment's value and the screen's or application's.
- A4. A bundle: `bundle: nil` against `Bundle.main`; a name that only another bundle has, asked with that bundle and
  with `nil`; a name that only the main bundle has, asked with the other bundle (nothing, or the main one's).
- A5. A name that finds nothing: zero size or another; with and without `resizable()` and a fixed frame; whether it
  takes default spacing in a stack; with `scaledToFit()`. Candidates: an empty view of size zero, a view that keeps the
  offered size, or no view at all.
- A6. Equality: `Image("a") == Image("a")`; with `bundle: nil` against `.main`; against `Image(uiImage:)` of the same
  set; two images that differ only in rendering mode or interpolation.
- A7. Whether a change of the name by state changes frames, and the `body` count of a child that stores the `Image`.

### Scaling

- A8. A named image with `resizable()`, then `scaledToFit()`, `scaledToFill()` and `aspectRatio(2, …)` in frames wider
  and taller than the image: the image's frame and the size the parent sees.
- A9. `scaledToFit()` and `scaledToFill()` without `resizable()`, and on a view that is not an image (a color, a fixed
  frame): the size kept, or a ratio imposed. Without an ideal size the ratio taken is the question.
- A10. The `CGSize` form against the `CGFloat` form of the same ratio: equal frames or not. Zero and negative components
  are degenerate input.
- A11. Under `.fill`, the color sampled just outside the frame: the image (not clipped) or the background.

### Rendering mode

- A12. The color of a template: the foreground style of the environment, the tint, or the label color when neither is
  set; and in a button's label, with and without `tint`.
- A13. Partly transparent pixels of a template: the source alpha kept (and multiplied by the style's), or full color.
- A14. Precedence: a set with the template intent with `.original`, a set with the original intent with `.template`, a
  set with no intent (which is drawn as which), a `UIImage` of `alwaysTemplate` with `.original`, `renderingMode(nil)`
  after `.template` (the asset's own mode, or unchanged), and two calls in a row (first or last wins).
- A15. Whether the mode survives a later `resizable()` and an earlier one equally.

### Interpolation

- A16. The default: which of the four levels the pixels of a plain `resizable()` image equal, for a 2 by 2 image of four
  colors scaled to a large frame; sample on and between the source pixel centers and at the edges.
- A17. Whether `low`, `medium` and `high` differ from one another at those points, when scaling up and when scaling down.
- A18. Whether the level applies to an image that is not resizable but still resampled (a 1x image on a screen of scale
  3), and whether `interpolation` before and after `resizable()` give the same pixels.

## Not probed

- The accessibility label of an image made by name, and its localization (D1). A label read through the snapshot's
  `accessibility` entry, for a name with and without a translation, would settle it.
