<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Canvas

Spec memo for `Canvas` with `GraphicsContext`: filling and stroking paths with shadings of colors and gradients, drawing images and resolved text, opacity, blend mode,
clips, transforms, the filters of blur and shadow, and layers, in the size the canvas gets. Views and size rules are in [ViewCore](ViewCore.md) and [Layout](Layout.md),
paths, stroke and fill styles in [Shapes](Shapes.md), gradients as shape styles in [Gradients](Gradients.md), text in [Text](Text.md), Core Graphics' own drawing in
[CGContext](../CoreGraphics/CGContext.md), [BlendModes](../CoreGraphics/BlendModes.md), [ClipMasks](../CoreGraphics/ClipMasks.md), [Shadows](../CoreGraphics/Shadows.md) and
[Gradients](../CoreGraphics/Gradients.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Canvas.md).

D1–D26 are from the documentation; "Oracle answers" gives what the recordings of the public probes under `conformance/goldens/SwiftUI/Canvas/` add and where they
differ from the documentation. The Core Graphics memos say nothing about what SwiftUI does.

## Scope

What must match: the frame of the canvas and of its neighbors, the size the renderer is given, sample points of what is drawn, the values the context and resolved
objects answer, and how often the renderer and `body` run, for views whose updates come to rest and for ordinary sizes. At most 60 public probes. Single pixels of
antialiased edges, filtered images, gradients, blurs and shadows are bounded by PROMPT.md §7.6, "Single pixels in a line of an app". A unit test on the picture of a session
(`nashi screenshot`) finds each drawn part, texts among them, at its place.

## Sources

Fetched 2026-12-24 in JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S is `https://developer.apple.com/documentation/swiftui`,
G is S/graphicscontext.

| Tag | Page |
|---|---|
| [Canvas] [C.init] [C.opaque] [C.mode] | S/canvas, S/canvas/init(opaque:colormode:rendersasynchronously:renderer:), S/canvas/isopaque, S/canvas/colormode |
| [CRM] | S/colorrenderingmode and its cases |
| [GC] | G |
| [fill] [stroke] [stroke.s] | G/fill(_:with:style:), G/stroke(_:with:linewidth:), G/stroke(_:with:style:) |
| [Shading] | G/shading, and its color, linearGradient, radialGradient, conicGradient, style and foreground pages |
| [GO] | G/gradientoptions and its members |
| [resolve] [draw] | G/resolve(_:) and its overloads, G/draw(_:in:style:), G/draw(_:at:anchor:), G/draw(_:in:) and their overloads |
| [RI] [RT] | G/resolvedimage with size, baseline, shading; G/resolvedtext with shading, measure(in:), firstBaseline(in:), lastBaseline(in:) |
| [opacity] [blend] [modes] | G/opacity, G/blendmode-swift.property, G/blendmode-swift.struct and pages of plusDarker, plusLighter, copy |
| [clip] [clipLayer] [bounds] [inverse] | G/clip(to:style:options:), G/cliptolayer(opacity:options:content:), G/clipboundingrect, G/clipoptions/inverse |
| [xf] | G/scaleby(x:y:), G/translateby(x:y:), G/rotate(by:), G/concatenate(_:), G/transform |
| [filter] [blur] [shadow] [SO] [BO] [FO] | G/addfilter(_:options:), G/filter/blur(radius:options:), G/filter/shadow(color:radius:x:y:blendmode:options:), the pages of the shadow, blur and filter options |
| [layer] | G/drawlayer(content:) |
| [Angle] | S/angle and the pages of its members |
| [W] | https://developer.apple.com/videos/play/wwdc2021/10021/ |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): the `Canvas` initializers show `@ContentBuilder` there; the gradients of `AnyGradient` (iOS 18)
are not declared.

## Documented behavior

### The view

- D1. `Canvas` is a view for immediate-mode drawing. Its renderer closure gets a context, `inout`, and the current size of the view [Canvas] [C.init]. The closure is imperative code,
  not a view builder [W]. The canvas calls it whenever it needs to redraw [C.init].
- D2. `opaque` (default false) says the canvas is fully opaque; drawing a non-opaque image into such a canvas is undefined. `colorMode` is `.nonLinear` by default;
  `rendersAsynchronously` is false by default and allows presenting later than the parent [C.init] [C.opaque].
- D3. A canvas offers no interaction and no accessibility for single elements; modifiers can be added to the canvas as a whole [Canvas] [W].
- D4. `.nonLinear` works in gamma-corrected sRGB; `.linear` and `.extendedLinear` do not correct for gamma, and only the extended one keeps components outside 0 to 1 [CRM].

### The context and its state

- D5. A context is a drawing destination together with a full copy of the drawing state. It refers to one layer of a tree of transparency layers. Changing a copy of a context
  (`var c = context`) does not change the original, while both draw into the same layer [GC] [W].
- D6. State (clip, filter, opacity, blend mode, transform) applies to drawing done after it is set, and never changes what is already drawn. Drawing is in order, so a later
  operation lies above an earlier one [GC] [opacity] [W].
- D7. The context's environment starts as a copy of the environment of the enclosing view and is what images and colors are resolved in [GC].

### Fill, stroke and shadings

- D8. `fill` fills the region of the path with the shading, rasterized by the fill style; the transform, clips and filters take part [fill].
- D9. `stroke(_:with:lineWidth:)` outlines with `lineWidth` (default 1) and every other stroke-style property at its default; the other form takes a whole `StrokeStyle` [stroke] [stroke.s].
- D10. Color shadings come from a `Color`, from red, green, blue and opacity, or from white and opacity in an `RGBColorSpace` (default sRGB, opacity 1) [Shading].
- D11. A linear gradient shading has an axis from `startPoint` to `endPoint` in current user space; colors map onto lines perpendicular to the axis. A radial one is centred at
  `center` and runs from `startRadius` to `endRadius`, in user-space distances. A conic one sweeps fully around `center`, starting and ending at `angle` (default zero) [Shading].
- D12. Without options a gradient does not repeat outside its range. `repeat` repeats it with the same ends each time; `mirror` reverses every other repetition and wins over
  `repeat` when both are set. `linearColor` interpolates in linear color [GO].
- D13. `style(_:)` takes any `ShapeStyle`; geometry in unit coordinates refers to the rectangle of the object drawn, and the style may affect blend mode and opacity.
  `foreground` is the foreground style of the context's environment [Shading].

### Images and text

- D14. `resolve` fixes an `Image` or `Text` in the context's environment (display scale, color scheme among its values). The `draw` methods that take the unresolved value
  resolve it themselves [resolve] [draw] [W].
- D15. A resolved image has `size`, `baseline` (distance from the top; the height when the image has none) and `shading`, which is `foreground` for a template image and nil
  otherwise; a shading set on it colors the image [RI] [W].
- D16. `draw(_:in:style:)` draws an image with the rectangle as its layout frame; `draw(_:at:anchor:)` puts the point `anchor` (a `UnitPoint`, default centre) of the image at
  `point` [draw]. WWDC shows an image drawn at the origin centred on it [W].
- D17. Resolved text answers `measure(in:)` for an area, `firstBaseline(in:)` (distance from the first line's ascender to its baseline) and `lastBaseline(in:)` (from the first
  line's ascender to the last baseline). Its `shading`, `foreground` by default, fills the parts of the text that have no color of their own [RT].
- D18. `draw(_:at:anchor:)` anchors a point of the text's ideal size at `point`; `draw(_:in:)` uses the rectangle as the layout frame of the text [draw].

### Opacity, blending, clips, transforms

- D19. `opacity` affects content drawn after it is set [opacity]. `blendMode` says how that content combines with what is already there [blend]. The modes are `normal` and the
  separable, non-separable and Porter-Duff names declared [modes]. `plusLighter` is `min(1, S+D)`, `plusDarker` is `max(0, 1 - ((1-D) + (1-S)))`, `copy` replaces the
  destination by the source even where the source is transparent [modes].
- D20. `clip(to:style:options:)` adds a shape to the context's clips and affects later drawing only; `clipToLayer` takes the alpha of what its closure draws into a new layer,
  times its `opacity` (default 1), as the mask. With `inverse`, `1 - alpha` is used [clip] [clipLayer] [inverse] [GC].
- D21. `clipBoundingRect` is the bounding rectangle of the intersection of all current clips in current user space [bounds].
- D22. `scaleBy`, `translateBy` and `rotate` are `transform = transform.scaledBy(...)`, `.translatedBy(...)` and `.rotated(by: angle.radians)`; `concatenate(m)` is
  `transform = m.concatenating(transform)` [xf]. `Angle` holds a geometric angle readable in radians or degrees, with `zero`, `degrees(_:)` and `radians(_:)` [Angle].

### Filters and layers

- D23. A filter added by `addFilter` affects later drawing only. Each drawing operation is rasterized into an implicit layer with no blending, opacity or clip, filtered, and
  composited with the current blend mode, opacity and clips. The blend mode may then act beyond the shape, inside the clip [addFilter].
- D24. `blur(radius:)` is a Gaussian blur whose standard deviation is `radius`. `opaque` divides each pixel by its alpha (undefined for input that is not opaque);
  `dithersResult` dithers. `FilterOptions.linearColor` computes in linear color [blur] [BO] [FO].
- D25. `shadow` blurs the alpha of the object, multiplies it by the color (default sRGB-linear black at 0.33), shifts it by `x` and `y` (default 0) and blends it with
  `blendMode` (default normal) into a new layer below the source. `radius` is only "a measure of how far the shadow extends". `shadowOnly` omits the object, `shadowAbove`
  draws the shadow over it, `disablesGroup` composites object and shadow separately into the current layer, `invertsAlpha` inverts the shadow's alpha; with `shadowAbove`
  and `sourceAtop` this makes an inner shadow [shadow] [SO].
- D26. `drawLayer` gives its closure a new context that stands for a new transparency layer, and draws that layer into the current context when the closure returns [layer].

## Oracle answers

Probe names are those of `SwiftUI/Canvas`.

- O1 (E1). The canvas takes a finite proposal, zero included, and 10 points on an axis proposed nil or infinity (`size_proposed`). The renderer's size is the frame's
  rounded to pixels: 50.5 by 33.25 is given as 50.666667 by 33.333333 (`size_fixed_and_fractional`).
- O2 (E2, E3). The origin is the top-left corner, y grows downward and the transform starts as the identity (`origin_and_axis`). Drawing past the frame is cut off
  (`drawing_beyond_frame`).
- O3 (E4). Where nothing is drawn the views behind show, with `opaque` true as with false (`background_where_empty`).
- O4 (E5). The renderer runs once at first and again when the body passes a new closure or size. A write that leaves the value as it was runs neither the body nor the
  renderer (`renders_after_captured_change`). The picture also follows a change that no `body` passes on: of an observed property only the renderer reads, without the
  body; of such a `@State`, with the body of its view; and of the foreground style, the font or the color scheme above a view whose stored values stay the same, without
  that view's body (`redraw_samples_after_change`). How often the renderer runs for these is under "Not probed".
- O5 (E6). `.color` shadings of sRGB and sRGBLinear components are those colors. The components of a Display P3 shading are taken as linear sRGB ones, with no change of
  gamut, while a Display P3 `Color` given to `.color(_:)` is converted (`color_shading_spaces`). `.foreground` is the environment's foreground style, not the tint,
  except in a button's label, where `.color(.primary)` stays the label color (`color_shading_semantic`, `foreground_shading`).
- O6 (E7). A gradient given to `style` has its unit points in the path's bounding rectangle, not the clip's or the canvas', and mixes colors as a gradient on a shape
  does (`style_shading_unit_rectangle`). The secondary level under a foreground color is that color at half its opacity, in both styles
  (`style_shading_hierarchical`). `style_shading_lower_levels` records the levels below, which the target does not declare.
- O7 (E8, E9). A shading gradient mixes in encoded sRGB, holds its end colors outside its range, and takes `repeat`, `mirror` (which wins) and `linearColor` as D12 says.
  The conic sweep turns clockwise on the screen from `angle`. Its geometry is in the user space current at the drawing (`linear_outside_range`,
  `linear_repeat_and_mirror`, `radial_radii`, `conic_sweep`, `gradient_across_transform`).
- O8 (E10, E11). `eoFill` leaves the overlap out; a stroke of width 0 draws nothing; caps, joins and dashes are those of the shape; the width is in user space, so
  unequal scales widen one direction only (`fill_even_odd`, `stroke_line_widths`, `stroke_style_against_shape`, `stroke_under_scale`).
- O9 (E12, E13). The transform composes as D22 says, and a positive angle turns clockwise on the screen (`transform_composition`). `opacity` reads back as set, also
  outside 0...1, draws clamped, and multiplies the alpha of colors and gradients (`opacity_read_back`, `opacity_on_alpha_and_gradient`).
- O10 (E14). A layer starts with opacity 1, the normal mode and the outer transform and clip bounds; the outer opacity and filters apply to the layer as a whole
  (`layer_starting_state`, `layer_opacity_as_whole`, `layer_filter_as_whole`).
- O11 (E15). Blend modes combine with what the canvas holds, not with the views behind it (`blend_over_opaque`, `blend_over_half_transparent`,
  `blend_against_views_behind`).
- O12 (E16, E17). With no clip `clipBoundingRect` is the canvas' bounds; disjoint clips give the null rectangle; an inverse clip does not change it; a path's clip gives its
  bounding rectangle. A clip keeps the transform of the time it was set. `clipToLayer` masks with the layer's alpha times `opacity`, inverted on `inverse`; without
  `inverse` it narrows the bounds to the geometry drawn into its layer, not to the pixels touched: a fill's path bounds, a stroke's path bounds outset by half the line
  width (also on a slanted line), within the canvas; a faint drawing counts as an opaque one, and nothing gives the null rectangle (`clip_bounding_rect`,
  `clip_time_transform`, `clip_inverse_and_style`, `clip_to_layer_mask`).
- O13 (E18). A resolved image's size is the image's in points and its baseline the height; only a template has a shading. Drawing into a rectangle stretches the image,
  resizable or not; `anchor` places that unit point of the image at the point. A shading colors an image by its alpha (`resolved_image_values`,
  `image_into_rectangle`, `image_at_anchor_points`, `image_shading_assigned`).
- O14 (E19). `measure(in:)` is what a `Text` of the same font takes in that proposal, and the baselines are its first and last. `draw(_:in:)` lays the text out from the
  rectangle's top-left corner within its size. A text with a color of its own keeps it against `shading`; the canvas' `font` is inherited (`text_measured_size`,
  `text_into_rectangle`, `text_at_anchor_points`, `text_color_and_shading`, `text_takes_canvas_font`).
- O15 (E21, E22). A shadow's standard deviation is its `radius`, as a blur's is (`shadow_falloff`, `blur_spread`). An opaque blur of an opaque fill is solid past
  its edge.
- O16 (E23). A filter takes the transform that is current at `addFilter`, whatever the transform of the drawing: a shadow's offset is in that user space, and a
  radius is scaled by it, across and down by the scales of those axes (`shadow_offset_under_transform`).
- O17 (shadow options). `shadowAbove`, `shadowOnly` and `disablesGroup` are as D25 says. Under `invertsAlpha` the shadow has, before the shadow color's alpha, the
  alpha of a color shading less what the object covers there; for a gradient or an image it has 1 less the object's alpha (`shadow_option_members`).
- O18 (E24, E25). The raw values: blend modes as `CGBlendMode`'s, of type `Int32`; `inverse` 1; `repeat` 1, `mirror` 2, `linearColor` 4; filter `linearColor` 1;
  `opaque` 1, `dithersResult` 2; `shadowAbove` 1, `shadowOnly` 2, `invertsAlpha` 4, `disablesGroup` 8, the options' of type `UInt32`. `BlendMode.init(rawValue:)` takes
  any number and does not fail. `Angle` converts by π/180, `init()` is `zero`, `<` compares radians (`raw_values_of_members`, `compile_blend_modes`).
- O19 (E20). The filter added last acts first: a blur added before a shadow takes the object and its shadow each by itself (`filter_later_drawing_order`, its
  opaque blurs).
- O20. A right-to-left layout does not mirror the canvas' coordinates or its drawing (`origin_and_axis`).
- O21 (strength of a shadow; the probes `glow_*`, and the recording of `Tests/GlowApp`, `recorded-launch.json`, which changes more at a time; eight samples along
  a row, radius 12 unless said). Of the four things that could carry a weaker shadow, it is the thin shape, filled or stroked, and only where the `Canvas` draws
  it itself:
  - Color: a gray, `.cyan` and `.cyan` at half opacity scale the shadow of the black stroke by their components and alpha (`glow_black_shadow_in_layer`,
    `glow_gray_shadow_in_layer`, `glow_half_alpha_in_layer`).
  - Compositing: over nothing, an opaque color and a gradient the shadow has one alpha, composited source-over (`glow_over_opaque_color`, `glow_over_gradient`,
    `glow_over_color_direct`, `glow_over_gradient_direct`; over white in the recording of the app).
  - Several shapes drawn one after another: their shadows add up, each as weak as alone (`glow_three_strokes_direct`).
  - Thin shape: a filled rectangle 60 wide casts the Gaussian of deviation `radius`, as O15 says (`glow_filled_rectangle`). A filled rectangle 4 wide casts the
    same weaker shadow as a stroke of 4 (`glow_thin_fill_direct`, `glow_stroke_direct`). Strokes of 1, 4 and 12 drawn directly peak at 5, 23 and 85 of 255 where
    that Gaussian gives 8, 33 and 98, and fall off sooner (`glow_thin_stroke_direct`, `glow_broad_stroke_direct`); a stroke of 4 does so at radius 4 and 24 too
    (the app). The same stroke under `blur`, the same strokes inside `drawLayer` (`glow_stroke_in_layer`, `glow_thin_stroke_alone`, `glow_broad_stroke_alone`,
    `glow_three_strokes_in_layer`) and under `View.shadow` (`glow_view_stroke`, `glow_view_thin_stroke`, `glow_view_broad_stroke`, `glow_view_three_strokes`,
    `glow_view_filled_rectangle`, `glow_view_black_shadow`, `glow_view_half_alpha`) are the Gaussian's, within 7 levels.

  No rule explains the thin shapes drawn directly: a filter that keeps the edge of a wide fill adds up to the same total for a thin one, and iOS's total is 0.4
  to 0.7 of it, by the shape's width against the radius. The target draws the Gaussian there too (PROMPT.md §7.6, "Single pixels in a line of an app").

## Drawing

The canvas is one bitmap of the frame's pixels, made as "When pixels are made" says. Each operation makes its coverage and its colors over the pixels it can reach, passes them through the filters, the last added
first, and composites them with the clip's mask, the opacity and the blend mode; without filters the mode acts only where the object covers. A blur is three box
blurs, which approximate the Gaussian.

## When pixels are made

Nashi's own behavior, not Apple's: no part of it can be observed by a renderer. The renderer runs in the same layout passes, with the same size and context, as
when every pass painted. A call of the context does at once all the renderer or the app can observe or that can trap: it resolves colors, shadings, images and texts,
measures and lays out text, updates the clip bounds and the drawn bounds, and checks the arguments. Fills and clips check the same transformed curve coordinates that
adding the path to a one-pixel context would check. A stroke or text trial can be reused for the same transformed inputs.
Plain images with fixed bytes can reuse a trial at the same destination and
bitmap transform, with a weak reference to the image. Deferred images
whose drawing can invoke a mutable provider or resolve a tint or appearance
still run their trial.

Each mounted canvas and its layers share the trials used by its previous
and current renderer invocations. Entries that are no longer used expire
at the end of a renderer invocation. The same lifetime applies to resolved
framework colors, gradient stops and samplers, and perceptual ramps for
fixed gradient styles. A change of appearance or interface level uses a
new color cache.
What depends on the
width of a bitmap is checked at the call too: compositing on a layer, or merging a filtered region, more than 16384 pixels wide traps there. What is left, the pixels, is kept as a list of operations, each with the state it was drawn with: coverage, the colors of gradients, filters,
clip masks, layers and compositing. The list is painted once, when the canvas' layer is first asked for its contents: by `nashi screenshot`, a frame of a live
client or a window, `drawHierarchy`, another rendering of the layer into a context, or a recording. A list that a later pass replaces is dropped unpainted. An image
drawn into a canvas by a subclass of `UIImage`, an animated one or one with cap insets is made at the call, since drawing it may run the app's code or trap. Such pixels
are kept only up to those of two layers: then the surface paints what it has into one. A clip's mask is made while the list is painted and kept only as long as a
later operation or clip draws through it, so a picture's memory does not grow with the number of clips drawn one after another.

The same holds for two other bitmaps a pass made: a shape's fill in one color, and a text in one color without underline or strikethrough (decorated text is painted
at once, since a face without the line's metrics traps). Shadows and the other layer effects were made only by a picture already. Gradient fills, strokes of shapes,
symbols and images are still made in the pass.

With a `TimelineView(.animation)` behind a full screen, what a pass costs is then layout, the renderer's own code and the recording; a test
(`Tests/NashiBuildTests/test_canvas_when_seen.py`) holds the start with its first tree, and one tap, to 10 s of processor time each on the settled clock, with a
build of kind `full`. In `realtime` a timeline shows the latest entry that has arrived, so a pass longer than 1/120 s leaves out the entries in between, and input is
served between two passes; the same test shows it with a renderer that takes 0.2 s.

## Speed

A target's rule, with no oracle behind it: a screen full of drawing is to be drawn fast enough to watch. The screen measured is that of
`Tests/NashiBuildTests/SwiftUIFrameCost.swift`: a full-screen canvas in `TimelineView(.animation)` with 150 translucent circles that the date moves, a third with a
linear gradient, a sixth blurred and a sixth with a shadow, under a bobbing image of the screen's width and a capsule button with a shadow, at 402 by 874 points
and three pixels to a point. The test starts the motion by a tap on the button, so that the session is at rest until then.

**Reached.** A frame of a live client, without a PNG, took 11.5 s of processor time before and takes about 350 to 375 ms now. The aim of 33 ms of the machine's
time is not reached: with the clock running as the machine's, a picture reaches a client every 160 to 175 ms at best and every 240 to 300 ms on average. The test
holds 550 ms of processor time, one and a half times what was reached, where 250 ms was asked for. The test printed 379 ms at a load of 170, on the code merged
with "When pixels are made" above; the tables below were measured before that merge, when a pass still painted the canvas.

**Wall time.** A live client in `clock mode realtime` that takes 60 pictures one after another, on 32 processors. The machine was never idle, so the two versions
of the code were run alternately, the one before the last two bullets below and the one with them:

| | Load | Wall ms a picture: best | best tenth | median | mean | Processor ms a picture |
|---|---|---|---|---|---|---|
| Pictures sent from the main queue, coverage rendered anew | 72 | 93 | 412 | 1560 | 2271 | 2085 |
| | 39 | 162 | 389 | 1110 | 1301 | 2321 |
| Now | 105 | 157 | 175 | 215 | 242 | 341 |
| | 65 | 173 | 200 | 267 | 299 | 334 |

A picture of 12.6 MB left the app in some 26 pieces, each of which waited for a turn of the main queue behind the frames drawn there, so six or seven frames were
drawn for each picture that arrived.

**Profile.** Processor time in milliseconds of each part, with timers in the code that were taken out again, built `full`. "Before" was measured at a load of 10
to 25, "after" at a load of 50 to 90, where the same work takes more processor time. "Screenshot" is the first `nashi screenshot` of the screen at one time, with
the paint at launch; "frame" is one frame of a live client under the manual clock, the mean of 30 (10 before).

| Part | Screenshot before | after | Frame before | after |
|---|---|---|---|---|
| Canvas: coverage of the paths | 539 | 74 | 528 | 62 |
| Canvas: colors of the fills and gradients | 72 | 17 | 69 | 17 |
| Canvas: blurs of 25 shapes | 152 | 47 | 146 | 42 |
| Canvas: shadows of 25 shapes | 49 | 43 | 48 | 36 |
| Canvas: laying the shapes over one another | 82 | 65 | 75 | 49 |
| Canvas: the rest of a paint | 27 | 35 | 30 | 24 |
| The canvas' picture onto the screen | 2519 | 21 | 2483 | 11 |
| The screen-wide image and the button's pictures, drawn | 7611 | 16 | 7586 | 15 |
| Scaling the image (the result is kept) | 121 | 5 | — | — |
| Shadows of layers | 45 | 44 | 39 | 6 |
| Clips of layers | none | none | none | none |
| Putting layers together, and the rest of the layers | 404 | 30 | 373 | 21 |
| Status bar and home indicator | 164 | 284 | 39 | 19 |
| SwiftUI's pass over the views: built, measured, the label and the capsule drawn | not split | 88 | not split | 13 |
| The screen made into the client's bytes: bitmap, copy, straight alpha | not split | 9 | not split | 6 |
| Sending the picture | — | — | not split | 3 |
| PNG | 494 | 754 | — | — |
| Outside every timer: the run loop, the request, handing work to threads | — | — | 70, with the three above | 25 |
| Whole process | 12400 | 1570 | 11500 | 349 |

**What is made of it.** No sample of the screen, or of the two pictures of each filter, blend mode and gradient kind, differs by more than one level of 255 from the
picture drawn before (the test compares every pixel).

- When a canvas is painted, its fills and strokes are made ready apart, side by side on the processors, 64 at a time, and every drawing is laid on the layer in
  order. Text, images and the layers of `drawLayer` are made ready one at a time on the main thread.
- A layer in which anything widens a difference (a blend other than the normal one, an opaque blur, a shadow in another mode, a clip to a layer's mask) is made
  with `CGContext`'s own coverage and arithmetic throughout. Else a curve's coverage may be a level off: one convex contour takes the area of each pixel from
  sums over its chords (ADR-0381), other curves a grid an eighth as fine; a blur of one color's cover blurs the alpha alone; a gradient along a line mixes its
  stops premultiplied, from the position of each pixel's center, so a center on a hard stop takes the color after it. A view's effect applied to the canvas'
  picture later sees those levels.
- A blurred or shadowed shape is kept while its covered pixels, its color and its filters stay, so it is filtered once however long it rests.
- A canvas lays the normal mode and its filtered parts on in rows of words, and its blurs run eight lines at once in a vector. The layer's rows are shared
  among the processors in bands of 128, each of which takes the drawings of the normal mode in order; a drawing of another mode is composited by `CGContext`
  between them, one at a time. Laying the shapes of one frame took 10 to 13 ms of wall time (the median of 62 frames, twice) against 35 to 40 ms on one
  processor, at a load of 70.
- `CGContext` draws an upright RGBA image, at its size or enlarged, and ends a normal transparency layer a row at a time, and walks no more of a row in a fill
  than the coverage reaches.
- The shadow of a layer is kept while the alpha that casts it, its radius and its offset stay; a system icon's outline is read once.
- The coverage of the last curved fills of `CGContext` is kept, so that the button's capsule and label, which SwiftUI draws again in each of its two passes of a
  frame (one for the timeline, one for the animation), are rendered once. That took the pass from 60 to 13 ms.
- A live picture that the socket does not take at once is written on a thread of the client's own
  ([SessionRequests](../NashiHost/SessionRequests.md), "Live stream").

**Where it stops.** A tenth of the frame is 35 ms. Outside the canvas and the layers, the frame has SwiftUI's pass (13 ms), the client's bytes (6 ms), the
sending (3 ms) and what no timer covers (25 ms): none is a tenth, even gone whole. Of the parts that are, no further step is expected to bring one; these are
estimates from the profile, not measurements. Coverage (62 ms) is a zeroed buffer and one sum for each pixel of every shape's box, and skipping the pixels inside
a shape could save some 30. Laying the shapes on (49 ms of processor time) is one pass over each shape's pixels, already shared among the processors. Blurs (42 ms) and shadows (36 ms) are a few operations for each pixel of each shape's margin, and fewer need other arithmetic than `CGContext`'s, which the
picture's bound does not allow.

## Not probed

Each of these takes what is named here, or traps with the member's name.

- Accessibility of a canvas (D3): none is made. `rendersAsynchronously` draws at once.
- How often the renderer runs after a change of a `@State` or observed property that only it reads, and after a change of the environment alone (foreground style,
  font, color scheme): a probe of these counts did not give one answer in three oracle runs. The target runs it once for each change.
- Gradient colors of unequal alpha: mixed premultiplied.
- A second shadow takes the layers before it as one object.
- The shadow of a thin shape drawn directly in the canvas (O21): the Gaussian, stronger than iOS. Widths of 24 and 40, and samples at every point across them,
  would bear on the rule.
- `clipBoundingRect` after a mask of square caps or sharp miter joins: the half-width outset. After a mask of images or text: their rectangles. After a mask drawn
  through filters: trap.
- Levels below the secondary of a color, and levels under a gradient: trap.
- A filter's radius under a shear, or under unequal scales that are turned; `FilterOptions.linearColor`, `BlurOptions.dithersResult`, `disablesGroup` with a mode other
  than normal: trap.
- The baseline of a symbol image, `draw(_:in:style:)` of an image without antialiasing, the color modes other than `nonLinear`: trap.

## Unspecified: confirm with a probe

The questions the probes were written for; "Oracle answers" has what they recorded.

Each point names what a probe must tell apart. "Sample" means a sample point inside an area of one color wherever possible.

- E1. The canvas' size: in a proposal of nil, of a finite size and of infinity (`fixedSize`, inside a `ScrollView`, with `frame`), whether it takes the proposal, 10 points, zero
  or another value; its frame and the `size` the renderer receives, also for fractional sizes and at display scale 3.
- E2. Where the origin lies and which way y grows: a small rectangle at (0, 0) seen top-left or bottom-left; `transform` read before any change (identity or not).
- E3. Whether drawing beyond the canvas' frame is visible or cut off (a rectangle that starts at negative coordinates, sampled outside the frame).
- E4. What a sample shows where nothing is drawn (the background behind, or a color), with `opaque` false and true, light and dark.
- E5. How often the renderer runs: at first appearance, after a state change it captures, after a change of a state it does not read, after a change of size; whether a state read
  only inside the closure invalidates the canvas; the `body` counts.
  Also whether the canvas redraws, and `body` runs, when a `@State` read only inside the closure changes, and when the environment alone changes (foreground style, font,
  color scheme set above a view whose stored values stay the same).
- E6. The color of `.color(...)` with sRGB, sRGBLinear and displayP3 components, of `Color.red` and of a semantic color in light and dark, and of `.foreground` under
  `foregroundStyle` on the canvas, outside and inside a `Canvas` in a button label.
- E7. `style(_:)` with a `LinearGradient` or `HierarchicalShapeStyle`: whether the gradient's unit points refer to the path's bounding rectangle, the canvas or the clip; samples
  in a path that covers half the canvas tell the three apart.
- E8. Gradient shadings: samples before the start and past the end without options (end color or nothing), with `repeat` and with `mirror`; the middle color of black to white
  with and without `linearColor`; the direction of the conic sweep (samples at 3 and 6 o'clock for a gradient of three colors) and where `angle` turns it.
- E9. Whether a gradient shading's geometry follows the transform that is current at drawing time or the one when the shading was made.
- E10. `fill` of a self-overlapping path with `eoFill` true and false; `stroke` with a width of 0, and with caps, joins and dashes compared with the same `StrokeStyle` on a shape.
- E11. The stroke width under `scaleBy` (scaled or not), and under unequal scales.
- E12. Rotation's sense (a rectangle rotated a quarter turn about the origin after a translation: which side it lands on) and the order of `translateBy` then `rotate` against
  the reverse.
- E13. `opacity` set outside 0...1 (clamped or not), read back; opacity on a gradient and on a color with alpha (multiplied).
- E14. Whether `opacity`, `blendMode`, filters and clips of the outer context apply to the layer as a whole or to each operation inside `drawLayer`: two overlapping
  rectangles of half opacity, inside a layer and without one; the state a layer context starts with (its `opacity`, `blendMode`, `transform`, `clipBoundingRect`).
- E15. Each blend mode over an opaque and a half transparent destination; whether the blend composites against the canvas only or also against views behind it (a canvas
  with `multiply` over a colored background).
- E16. `clipBoundingRect` with no clip (null, infinite or the canvas' bounds), after one clip, two disjoint ones, under a transform, and under an inverse clip.
  After `clipToLayer`, whether it follows the bounds of what the mask drew or of the pixels it touched: fractional, diamond and stroked masks.
- E17. Whether a clip path is taken with the transform at the time of `clip` or at the time of drawing; `clipToLayer` with a half transparent color (partial mask).
- E18. `resolve` of a `UIImage` of scale 1, 2 and 3 and of a template image: `size`, `baseline`, `shading` nil or not; `draw(_:in:)` of a resizable and a non-resizable image
  into a rectangle of another aspect (stretched or not); the `anchor` of `draw(_:at:)` at the four corners.
- E19. Resolved text: `measure(in:)` for a wide, a narrow and an infinite proposal and for a text of several lines, against the frame of the same `Text` view; the two
  baselines; `draw(_:at:)` with each anchor; `draw(_:in:)` into a rectangle too narrow (wrap or truncate) and too high (where the text sits); the default font and color in light
  and dark and under `.font` on the canvas; a `Text` with its own `foregroundStyle` against `shading`.
- E20. Filter order: two filters added in sequence (which acts first, or each on the result of the other) told apart by shadow then blur against blur then shadow.
- E21. The extent of `shadow(radius:)` relative to a Gaussian of that deviation: the alpha at distances of half, one and two radii from a straight edge; `radius` 0; negative radius.
- E22. `blur` of a single shape at radius 0 and 4: whether the blur spreads beyond the shape and past the canvas edge; with `opaque`, the edge of an opaque fill.
- E23. A shadow with `x` and `y` under `scaleBy` and `rotate` (offset in user space or in canvas space).
- E24. The raw values of every member of `BlendMode`, `ClipOptions`, `GradientOptions`, `FilterOptions`, `BlurOptions` and `ShadowOptions`, and the raw type of each. No page
  gives them, and they are data per member with no known rule, so the whole domain must be recorded. The declared raw type `Int` is a placeholder that comes from no source;
  the raw values probe records the name of the type, and the compile probe settles that `BlendMode.init(rawValue:)` is not failable.
- E25. `Angle`: `degrees` of `init(radians:)` and the reverse; `init()` against `zero`; `<`.
