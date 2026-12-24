<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Gradients

Spec memo for `LinearGradient` and `RadialGradient` with `Gradient`, its stops and `UnitPoint`, and for `AnyShapeStyle`, used as a fill, a foreground style, a
background and a view. Shapes are in [Shapes](Shapes.md), and the painting itself in [CoreGraphics/Gradients](../CoreGraphics/Gradients.md). What is left out is in
[the gaps file](../../known-gaps/SwiftUI/Gradients.md). The public goldens' answers are under "Oracle observations".

## Scope

What must match: the public values of the types; the frames of gradient views and of styled views; sampled pixels, within the tolerances of PROMPT.md §7.3.
The bound is ordinary sizes and finite inputs, with at most 50 public probes and up to six more for the ramp ("The ramp of a filled
rectangle"). The gradients are drawn by the gradients of Core Graphics.
The code is in `Sources/SwiftUI/Gradients.swift`; a shared file gets no more than a line that calls it.

## Sources

Fetched 2026-12-23, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [LG] [LG.i] | S/lineargradient, and its `init(gradient:…)`, `init(colors:…)`, `init(stops:…)` |
| [RG] [RG.i] | S/radialgradient, and its three initializers |
| [G] [G.c] [G.s] | S/gradient, S/gradient/init(colors:), S/gradient/init(stops:) and S/gradient/stops |
| [Stop] [loc] | S/gradient/stop with its `init(color:location:)` and `color`, S/gradient/stop/location |
| [UP] [UP.m] | S/unitpoint, and the pages of `init()`, `init(x:y:)`, `x`, `y` and the ten named points |
| [Any] | S/anyshapestyle, S/anyshapestyle/init(_:) |
| [SS] | S/shapestyle |
| [SS.lg] [SS.rg] | S/shapestyle/lineargradient(colors:startpoint:endpoint:) and (stops:…), S/shapestyle/radialgradient(colors:center:startradius:endradius:) and (stops:…) |
| [body] [in] | S/shapestyle/body, S/shapestyle/in(_:) |
| [fg] | S/view/foregroundstyle(_:) |
| [AG] [CS] | S/anygradient, S/gradient/colorspace with `device` and `perceptual` |

[CS] was read again on 2026-12-23, with S/gradient/colorspace(_:) and S/anygradient.

The pages describe a later SDK than the pinned oracle.

## Documented behavior

### Points

- D1. A `UnitPoint` is a fraction of a view's width and height, measured from its origin: the point of a view of a size is (x · width, y · height). Components outside 0...1
  give points outside the view [UP].
- D2. The origin is at the top left, with y downward. In a right-to-left environment it is at the top right, with x leftward [UP] [UP.m].
- D3. `init()` is the origin, as is `zero` [UP.m]. The named points are those of the alignments of the same names: the four corners, the middles of the four edges and the center
  [UP] [UP.m]. So `topLeading` is (0, 0), `top` (0.5, 0), `trailing` (1, 0.5), `bottomTrailing` (1, 1), and the rest accordingly.

### Gradient

- D4. A gradient is an array of stops, each a color and a location [G] [Stop]. `stops` can be read and set [G.s]; `color` and `location` are variables [Stop].
- D5. `init(colors:)` makes locations that space the colors evenly [G.c]. `init(stops:)` takes them as given [G.s].
- D6. A location is in 0...1 [loc].

### Linear and radial gradients

- D7. A linear gradient applies its colors along the axis from the start point to the end point. The unit points are mapped into the bounding rectangle of each shape that is
  filled with it [LG] [SS.lg].
- D8. A radial gradient applies its colors by the distance from the center, scaled to fit between the start and end radius. The center is mapped into the bounding rectangle of
  each filled shape [RG] [SS.rg]. The radii are lengths, not unit values [RG.i].
- D9. `init(colors:…)` and `init(stops:…)` stand beside `init(gradient:…)` [LG.i] [RG.i].
- D10. `ShapeStyle.linearGradient(colors:startPoint:endPoint:)`, `(stops:…)`, and the two `radialGradient` forms give a `LinearGradient` or a `RadialGradient` [SS.lg] [SS.rg].
  These four have no default argument.
- D11. Both types conform to `ShapeStyle` and `View` [LG] [RG]. As a view, such a style is a rectangle filled with it [body].

### Using a style

- D12. A style fills a shape (`fill`, `stroke`), is the foreground style of a view's text, shapes and template images, or is a background [SS] [fg].
- D13. The innermost `foregroundStyle` decides the foreground. A hierarchical style such as `.primary` sets no style of its own; it modifies the innermost one around it [fg].
- D14. `background(_:ignoresSafeAreaEdges:)` takes a `ShapeStyle`, with all edges ignored by default. A gradient is also a `View`; the form `background(_:alignment:)` for a view
  is disfavored among the declarations here, so `.background(gradient)` uses the style form.

### AnyShapeStyle

- D15. `AnyShapeStyle(style)` erases the type of a style [Any].

### Color space

- D16. A gradient can be given the color space in which it interpolates: `perceptual`, a perceptual color space, or `device`, the color space of the output [CS].
  The pages read name neither the perceptual space nor the default of a `Gradient`, and give no formula for the ramp. `colorSpace(_:)` itself is left out
  ([gaps](../../known-gaps/SwiftUI/Gradients.md)).

## Unspecified: confirm with a probe

Probes use colors made from a `UIColor`, `Color.black`, `Color.white` or `Color.clear`: the other color names stop on the target ([gaps](../../known-gaps/SwiftUI/Gradients.md)).
Each point names the inputs that tell the answers apart; "Oracle observations" gives the answers found so far.

Values
- U1. The stored locations of `Gradient(colors:)` for zero, one, two, three and four colors (for one color 0, 0.5 or 1; for n colors i/(n−1) or another even spacing).
- U2. Whether `Gradient(stops:)` keeps unordered, repeated and out-of-range locations as given, or sorts or clamps them: read `stops` of [1.5 red, −0.5 blue, 0.5 green].
- U3. Equality of `UnitPoint`, `Gradient.Stop` and `Gradient`: field by field, or with order or normalization of stops (equal stops in another order; `Gradient(colors:)`
  against the same stops written out). Hashes of equal values.
- U4. The values of the ten named points and of `init()` (D3 by geometry; record all of them), and `x` and `y` after assignment.

Color along the ramp
- U5. The space of interpolation: device (encoded sRGB, as `CGGradient` with device or sRGB colors) or perceptual [CS]. Sample the middle and quarters of black to white, and of
  saturated red to green.
- U6. Alpha: opaque red to clear blue at the middle over white. Premultiplied interpolation gives no blue; separate interpolation gives some.
- U7. Past the two ends (start and end points inside the shape): the end colors continue, or the area stays clear. Both sides, for linear and radial.
- U8. Stops at one color only, one stop off 0 or 1 (e.g. single stop at 0.3), and an empty array: solid paint, nothing, or the process ends.
- U9. Stops unordered, coincident (hard edge and which color at the tie) and outside 0...1: as `CGGradient` draws them (CoreGraphics/Gradients U3–U5: nil, sorted), or another rule.
- U10. Whether samples equal those of `drawLinearGradient` and `drawRadialGradient` of Core Graphics at the same pixel positions, including its quantization of the ramp
  (CoreGraphics/Gradients U15) and any dithering: a long ramp, samples every few pixels.
- U11. Dynamic `UIColor` stops: resolved by the color scheme of the styled view's environment, after a change too.

Geometry
- U12. Diagonal axis on a non-square rectangle (200 by 50, `topLeading` to `bottomTrailing`): lines of one color are perpendicular to the axis in points, or follow the
  unit square. In the second case the other two corners have the color of 0.5.
- U13. A radial gradient on a non-square rectangle: circles or ellipses; the radii in points (D8) or scaled.
- U14. Degenerate geometry: equal start and end points; `startRadius` equal to, or greater than, `endRadius`; `startRadius` > 0 (inside: the first color or clear).
- U15. Which rectangle is "bounding" (D7): the frame or the path's bounds, for a custom shape whose path covers half its frame and one whose path reaches past it.
- U16. With `stroke`: the rectangle of the path or that of the stroked outline; a stroke of width 20 on a rectangle.
- U17. Whether the rectangle is rounded to pixels for a fractional frame.
- U18. Right to left: whether the gradient mirrors (start `leading`, end `trailing`; also a radial center at `leading`), under `fill` and as a view.
- U19. Unit points outside 0...1.

Views and layout
- U20. A gradient view's size in a proposal, in a stack with spacing, in a fixed frame, with an unbounded proposal, and its snapshot (the host's subviews and layers), compared
  with a `Color`.
- U21. A gradient view at the root, and `.background(gradient)` at the edge of the safe area: whether it paints into the safe area, and whether the gradient then maps to the
  extended rectangle or to the frame; the same with `ignoresSafeAreaEdges: []`.

Styles
- U22. `foregroundStyle(gradient)` on a stack of two shapes: each shape maps the gradient into its own rectangle, or all share one.
- U23. A gradient foreground on `Text` (one and two lines): the rectangle mapped (the frame of the text, a line, a glyph). Use large heavy glyphs and a hard-edged stop so that
  samples inside strokes tell the answers apart. Likewise `Text.foregroundStyle(gradient)`.
- U24. Over a gradient foreground: `.foregroundStyle(.primary)` inside it (keeps the gradient, D13), and an inner color (replaces it).
- U25. A gradient foreground in the label of an enabled and a disabled button, and on an unfilled shape there (the gradient or the tint).
- U26. `AnyShapeStyle` of a color, of a gradient, of `.primary` and of another `AnyShapeStyle`, as fill, stroke, foreground and background: the same pixels as the wrapped style;
  whether a `.primary` inside it still follows the outer foreground style.
- U27. Updates: a state change of the colors, stops, points, radii or of which style an `AnyShapeStyle` holds draws anew; the `body` counts for equal and changed input.

## Oracle observations

Public goldens of `conformance/goldens/SwiftUI/Gradients/`, named in backticks.

- U1, U2, U3, U4. n colors stand at i/(n−1), one color at 0, none give no stops (`colors_even_locations`). `Gradient(stops:)` keeps the stops as given
  (`stops_kept_as_given`); equality is by the fields and the order (`value_equality`); the named points are those of D3 (`unit_point_values`).
- U5. The ramp is perceptual. Along a stroke, the grays of black to white are those of Oklab (`stroke_mapping_rect`). Filled rectangles differ from it near
  dark values by up to about 13/255, and by up to about 17/255 near a zero channel of colored ramps (`ramp_interpolation_space`, `matches_core_graphics`,
  `irregular_stops_painting`). No rule for the difference is known. The samples are not those of `CGGradient` (`matches_core_graphics`, U10).
- U28. The stroke of black to white is the Oklab mix at every pixel within 1; the fill leaves it by up to 14 levels below the middle (`ramp_dense_black_white`).
- U29. White to black is the mirror image of black to white within 1, so the departure belongs to the lightness reached (`ramp_dense_white_black`).
- U30. Black to red: green and blue rise to 10 and 9 levels in the dark part and return to 0; red is within 6 of black to white's gray at the same pixel, and
  within 1 from x = 128 on (`ramp_dense_black_red`).
- U31. Red to green and (0.2, 0.4, 0.6) to (0.8, 0.9, 0.3) are the Oklab mix within 2 except next to the ends (`ramp_dense_two_colors`).
- U32. At width 200 black to white has, within about 1, the gray of width 320 at the same t (`ramp_dense_other_width`).
- U33. Three stops are the Oklab mix of each segment within 2, except by up to 8 at x = 100, 102 and 122 and next to the ends (`ramp_dense_three_stops`).
- U34. Rows of one ramp differ by at most 1 (the six `ramp_dense_*`).
- The first and last pixels of a filled ramp are blends with the white around it, such as 69 for black at x = 0 of width 320 (the six `ramp_dense_*`).
- U6. Alpha interpolates premultiplied (`alpha_interpolation`).
- U7. The end colors continue past both ends (`linear_past_ends`, `radial_past_ends`).
- U8. One stop paints its color, no stops paint nothing (`single_stop_painting`, `empty_stops_painting`).
- U9. A location smaller than one before it counts as that one; coincident stops make a hard edge; stops outside 0...1 keep their places (`irregular_stops_painting`).
- U11. Dynamic colors follow the styled view's color scheme (`dynamic_stop_colors`).
- U12, U13. The geometry is in points: lines of one color are perpendicular to the axis, and radial gradients are circles (`diagonal_axis_wide`, `radial_on_wide_frame`).
- U14. With equal start and end points, or equal radii, the whole area has the color the ramp has at 1, the last color of an evenly spaced gradient; with the
  start radius the greater, the formula of D8 holds as it stands (`degenerate_linear_axis`, `degenerate_radial_radii`).
- U35. The capture blends the end columns of plain black fills as it does those of a gradient, by the place of the edge: the first column records 85 at x = 1,
  69 at x = 41 and 47 at x = 101, for a plain fill and a black-to-white one alike. Where a black and a white rectangle meet at 40.75 it records 30 and 245
  (`edge_column_coverage`). So the blend is not the gradient's.
- U36. Of stops that coincide at an end, the inner one colors the area past it: for [red 0, green 1, blue 1] green past the end, for [red 0, blue 0, green 1]
  blue before the start (`irregular_stops_painting`). Without an axis both show green, and [red 0, blue 1.5] shows the mix at 1
  (`degenerate_linear_axis`).
- U15, U16. The rectangle is the frame of the shape view, whatever the path covers, for `fill` and `stroke` (`custom_path_bounds`, `stroke_mapping_rect`).
- U18. Right to left does not mirror a gradient (`mirrored_layout_direction`).
- U20, U21. A gradient view is sized as a `Color` (`gradient_view_sizes`). A gradient view at the root stays out of the safe area; as a background it reaches into it,
  with the gradient still mapped to the view's own rectangle (`safe_area_painting`).
- U22, U23. Each shape and each `Text` maps the gradient into its own frame (`stack_foreground_mapping`, `text_foreground_mapping`).
- U24, U25. `.primary` keeps the outer gradient and an inner color or gradient replaces it (`inner_foreground_styles`). In a button's label a gradient wins over the
  tint, and is not dimmed when disabled (`button_label_foreground`).
- U26. An erased `.primary` follows the outer foreground style (`erased_primary_inherits`).

## The ramp of a filled rectangle

What the goldens record of black to white, in levels of 255, with t the place of the pixel's center along the axis. The "Oklab" column is arithmetic, not an observation:
the gray whose Oklab lightness is t.

| Golden | Drawn as | t | Recorded | Oklab |
|---|---|---|---|---|
| `stroke_mapping_rect` | stroke, 120 wide | 0.254 | 35 | 35 |
| `stroke_mapping_rect` | stroke, 120 wide | 0.504 | 100 | 100 |
| `stroke_mapping_rect` | stroke, 120 wide | 0.754 | 175 to 176 | 175 |
| `ramp_interpolation_space` | filled, 200 wide | 0.253 | 46 to 47 | 35 |
| `ramp_interpolation_space` | filled, 200 wide | 0.503 | 100 | 100 |
| `ramp_interpolation_space` | filled, 200 wide | 0.753 | 179 | 175 |

The filled ramps of `matches_core_graphics` (320 wide, linear and radial) also have grays whose three channels differ by one level.

These goldens have too few points to give the curve. The dense probes record every pixel along the axis, at one pixel per point, of a filled rectangle 320 points wide,
and one probe may hold several ramps. Each point below states what its inputs tell apart.

- U28. Black to white, filled, beside a stroke of the same gradient over the same width (as `stroke_mapping_rect` maps it, with samples on the stroke's centerline):
  whether the stroke is the Oklab mix at every pixel, and where and by how much the fill leaves it.
- U29. White to black, filled: whether the ramp is the mirror image of black to white, so that the departure belongs to the lightness reached, or has the same departure
  at the same t, so that it belongs to the place along the axis.
- U30. Black to red: with one channel moving, whether the other two stay at zero, and whether the moving one follows black to white's curve in t.
- U31. Red to green, and two colors with no channel at zero (for example (0.2, 0.4, 0.6) to (0.8, 0.9, 0.3) in sRGB): whether one reparametrization of t before the Oklab
  mix accounts for all ramps, or a correction of each channel's value, or a mix in another space; and whether a zero channel changes the answer.
- U32. Black to white at another width (for example 200): whether the color depends only on t, or also on the length in pixels, as a ramp of a fixed number of steps or a
  dither of a fixed period would.
- U33. Three stops at uneven places (for example 0, 0.2 and 1, of colors with distinct channels): whether the curve starts again in each segment or spans the whole axis,
  and the color at the pixels next to the inner stop.
- U34. In any of these, the same column in a few rows: whether the color also varies across the axis (dithering).

Two points raised in review, outside the question of the curve:

- U35. The end columns of a filled rectangle (`edge_column_coverage`): every channel of the first and last four columns, and the column outside each, of plain black
  rectangles 320 and 200 wide and of black to white 81, 120, 200, 320 and 400 wide, and the columns where a black and a white rectangle meet at 40.75 in a frame 81.5
  wide. It tells a blend that any fill has at its edges from one of the gradient's own, and whether it depends on the width or on the place.
- U36. Stops that coincide at an end: with the axis inside the shape, which color holds before the start and past the end for [red 0, green 1, blue 1] and
  [red 0, blue 0, green 1] (the outer stop's or the inner one's; `irregular_stops_painting`); with equal start and end points, the color of the whole area for
  the same stops and for [red 0, blue 1.5] (the last stop's color, or the color the ramp has at 1; `degenerate_linear_axis`).

The probe set is closed after these. If no rule accounts for all of the recordings, PROMPT.md §7.6, "When no rule explains the recordings", holds: the best general
rule is drawn, no table of colors taken from a golden is held under `Sources/`, and the probes that differ only by the ramp's colors are named in the
[gaps file](../../known-gaps/SwiftUI/Gradients.md) with their largest difference.

## Drawing

The colors are sampled from the Oklab mix (Björn Ottosson, https://bottosson.github.io/posts/oklab/) of the sRGB colors, with alpha premultiplied, into a
`CGGradient` of the device space, which paints the covered pixels. Past an end of the unit ramp the color is that at 0 or 1; where stops coincide there, the one on the inner side gives it (U36). Without an axis, or between equal
radii, the area has the color at 1 (U14).

## Ended the process

A drawn gradient traps on a stop location, a mapped point, a radius or a color component that is not finite, on a negative radius, and on a stop color without
a resolution (`Color.red`).

## Not probed

- Infinite or NaN locations, points and radii; negative radii (a `radialGradient` with each).
- Stops outside 0...1 past an end of the axis: stops at −0.5 and 1.5 with the start and end points inside the shape.

## How to observe

As the `pixels_*` probes of [Shapes](Shapes.md): mount in a hosting controller in a window, take global frames by preferences, draw the hosting view with `drawHierarchy` into an
sRGB bitmap of one pixel per point, and record samples as `.sample` at offsets from measured frames, away from painted edges and from hard color steps.

## Declarations

- `api-docs/SwiftUI.json`: `LinearGradient`, `RadialGradient`, `Gradient.Stop` and `AnyShapeStyle` are whole under `SwiftUI/Gradients`. `Gradient` lists all the members of
  its page under `SwiftUI/Gradient`, those left out ([gaps](../../known-gaps/SwiftUI/Gradients.md)) among them. `UnitPoint` is not whole and is under `SwiftUI/UnitPoint`.
  The four static members are under `SwiftUI/ShapeStyle`, where `ShapeStyle` is.
- The entries of `Gradient.colorSpace(_:)` and of its conformances to `ShapeStyle` and `ScaleRange` name no compile probe, and no probe here names them: they are left
  out of this area ([gaps](../../known-gaps/SwiftUI/Gradients.md)), so a probe naming one would ask for a declaration the goal does not.
- `body` of the two gradient views is that of a `View` whose body is `Never`, with no declaration of its own. The documented body type [body] has no public name.
- The entries name these compile probes: `compile_unit_point_members`, `compile_gradient_members`, `compile_gradient_stop_members`, `compile_linear_gradient_members`,
  `compile_radial_gradient_members`, `compile_any_shape_style_members`, `compile_equality_members`, and `compile_conformances_<Type>` for `UnitPoint`, `Gradient`,
  `Gradient_Stop`, `LinearGradient`, `RadialGradient` and `AnyShapeStyle`.
