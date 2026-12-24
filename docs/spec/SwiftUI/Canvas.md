<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Canvas

Spec memo for `Canvas` with `GraphicsContext`: filling and stroking paths with shadings of colors and gradients, drawing images and resolved text, opacity, blend mode,
clips, transforms, the filters of blur and shadow, and layers, in the size the canvas gets. Views and size rules are in [ViewCore](ViewCore.md) and [Layout](Layout.md),
paths, stroke and fill styles in [Shapes](Shapes.md), gradients as shape styles in [Gradients](Gradients.md), text in [Text](Text.md), Core Graphics' own drawing in
[CGContext](../CoreGraphics/CGContext.md), [BlendModes](../CoreGraphics/BlendModes.md), [ClipMasks](../CoreGraphics/ClipMasks.md), [Shadows](../CoreGraphics/Shadows.md) and
[Gradients](../CoreGraphics/Gradients.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Canvas.md).

The oracle has not run for this area. Everything below is from the documentation or is marked as open. The Core Graphics memos say nothing about what SwiftUI does.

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

## Unspecified: confirm with a probe

Each point names what a probe must tell apart. "Sample" means a sample point inside an area of one color wherever possible.

- E1. The canvas' size: in a proposal of nil, of a finite size and of infinity (`fixedSize`, inside a `ScrollView`, with `frame`), whether it takes the proposal, 10 points, zero
  or another value; its frame and the `size` the renderer receives, also for fractional sizes and at display scale 3.
- E2. Where the origin lies and which way y grows: a small rectangle at (0, 0) seen top-left or bottom-left; `transform` read before any change (identity or not).
- E3. Whether drawing beyond the canvas' frame is visible or cut off (a rectangle that starts at negative coordinates, sampled outside the frame).
- E4. What a sample shows where nothing is drawn (the background behind, or a color), with `opaque` false and true, light and dark.
- E5. How often the renderer runs: at first appearance, after a state change it captures, after a change of a state it does not read, after a change of size; whether a state read
  only inside the closure invalidates the canvas; the `body` counts.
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
  a compile witness settles it, along with whether `BlendMode.init(rawValue:)` is failable.
- E25. `Angle`: `degrees` of `init(radians:)` and the reverse; `init()` against `zero`; `<`.

## Not probed

Nothing has been probed. Accessibility of a canvas (D3), `rendersAsynchronously`, and `dithersResult` are settled by no sample a probe can rely on.
