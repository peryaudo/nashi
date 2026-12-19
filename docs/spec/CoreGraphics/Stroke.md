<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/Stroke

Spec memo for stroking in a bitmap `CGContext` (PROMPT.md §7.6 step 2, a baseline area: nothing
under `Sources/`). Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-18): the oracle has not run for this area. Every item under
"Unspecified" is open; the expectations in it are the candidate answers, not results.
Facts cited as `CoreGraphics/BitmapContext` U*n* are oracle answers recorded in
[that memo](BitmapContext.md) with their goldens.

## Sources

Fetched 2026-12-18 from developer.apple.com (the JSON form of each reference page under
`https://developer.apple.com/tutorials/data/documentation/...`), at most one page per second.
`C` stands for `https://developer.apple.com/documentation/coregraphics/cgcontext`, `G` for
`https://developer.apple.com/documentation/coregraphics`, `Q` for
`https://developer.apple.com/library/archive/documentation/GraphicsImaging/Conceptual/drawingwithquartz2d`
(the archived Quartz 2D Programming Guide).

| Tag | Page |
|---|---|
| [C] | C |
| [width] | C/setlinewidth(_:) |
| [cap] | C/setlinecap(_:), G/cglinecap, with the pages of `butt`, `round`, `square` and `init(rawValue:)` |
| [join] | C/setlinejoin(_:), G/cglinejoin, with the pages of `miter`, `round`, `bevel` and `init(rawValue:)` |
| [miter] | C/setmiterlimit(_:), G/cglinejoin/miter |
| [dash] | C/setlinedash(phase:lengths:) |
| [color] | C/setstrokecolor(_:)-1sskg, C/setstrokecolor(gray:alpha:), C/setstrokecolor(red:green:blue:alpha:) |
| [path] | C/strokepath() |
| [rect] | C/stroke(_:), C/stroke(_:width:) |
| [ell] | C/strokeellipse(in:) |
| [seg] | C/strokelinesegments(between:) |
| [draw] | C/drawpath(using:), G/cgpathdrawingmode, with the pages of its five cases and `init(rawValue:)` |
| [comp] | C/setstrokecolor(_:)-4pd8p |
| [repl] | C/replacepathwithstrokedpath() |
| [Qpath] | Q/dq_paths/dq_paths.html |
| [Qov] | Q/dq_overview/dq_overview.html |
| [Qcol] | Q/dq_color/dq_color.html |

## Scope

The 49 entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/Stroke"`: fourteen
methods of `CGContext` and the enumerations `CGLineCap`, `CGLineJoin` and `CGPathDrawingMode`, whole.

- `CGContext` itself, path building, filling, the fill color, `setAlpha(_:)`, the state stack, the
  CTM and the clip belong to `CoreGraphics/BitmapContext`; the probes use them without this area
  listing them. `CGColor` belongs to `CoreGraphics/CGColor`.
- Pixels on the antialiased edge of a stroke are not recorded. `CoreGraphics/EdgeCoverage` covers
  the edges of fills only.
- Left without an entry though they have pages, and listed in `docs/known-gaps.md`:
  `setStrokeColor(_:)` taking a pointer to components [comp], `setStrokeColorSpace(_:)`,
  `setStrokeColor(cyan:magenta:yellow:black:alpha:)`, `replacePathWithStrokedPath()` [repl] and
  `setFlatness(_:)`. `setStrokePattern(_:colorComponents:)` belongs to `CoreGraphics/Patterns`;
  `CGPath.copy(strokingWithWidth:lineCap:lineJoin:miterLimit:transform:)` and the dashed copy to
  `CoreGraphics/PathDerived`.
- Curves and arcs added by `addCurve`, `addQuadCurve` and `addArc` are not stroked here; the curved
  outlines of the area are ellipses and rounded rectangles.
- `SendableMetatype`, which the enumeration pages list, has no entry.

**Two declarations named `setStrokeColor(_:)`.** The probes must pass a value of the static type
`CGColor`, so that the overload for a pointer [comp] is not chosen.

**Compile probes.** Each entry names its probe in `compileProbe`. `rawValue` has no page under the
enumerations; its entries cite the requirement of `RawRepresentable`, with the type `Int32` that the
pages of `init(rawValue:)` give. The conformances of one enumeration share
`compile_conformances_<Type>`.

Availability is what each page states. A platform for which a page gives no version is left out of
the entry; the pages of the three enumerations and of their members give none at all.

## Documented behavior

The line [width] [Qpath]
- D1. A stroke straddles the path: half the line width lies on either side.
- D2. The line width is in user-space units and is 1 by default. [width] asks for a value above 0.
- D3. Width, cap, join, miter limit, dash pattern and stroke color are part of the graphics state
  [Qov]. A value holds for every later stroke until it is set again.

Caps [cap] [Qpath]
- D4. `butt`, the default, ends the line exactly at the endpoint. `round` adds a half disc around
  the endpoint whose radius is half the width. `square` goes on past the endpoint by half the width
  and ends squarely.
- D5. The start of a subpath closed by `closePath()` is a junction and gets the join. A subpath that
  returns to its start by a line segment only has two ends there, and each gets the cap. [Qpath]

Joins [join] [miter] [Qpath]
- D6. `miter`, the default, extends the outer edges of both segments until they meet. `round` puts a
  disc of half the width as radius at the junction. `bevel` ends both segments as butt caps and
  fills the triangular notch between them [Qpath]. (The page of the case `bevel` describes a
  projection of half the width instead; see U12.)
- D7. With `miter`, when the miter length divided by the line width is greater than the miter limit,
  the junction becomes a bevel. The pages do not define the miter length; U13 asks for it.

Dashes [dash] [Qpath]
- D8. `lengths` alternates painted and unpainted lengths along the path in user-space units,
  beginning with a painted one. `phase` is how far into the pattern the line begins.
- D9. An empty array removes the pattern; strokes are solid again.

Color [color] [Qcol]
- D10. `setStrokeColor(red:green:blue:alpha:)` sets the stroke color space to DeviceRGB and the
  color; `setStrokeColor(gray:alpha:)` does the same in DeviceGray; `setStrokeColor(_:)` takes a
  `CGColor`. They are separate from the fill color.
- D11. Gray and alpha outside 0...1 are clamped. The RGB page gives the range of red, green and blue
  without saying what happens outside it.

Painting
- D12. `strokePath()` strokes the current path with the line width and stroke color of the state and
  then empties the path. [path]
- D13. `stroke(_:)` strokes the outline of a rectangle in user space; `stroke(_:width:)` does so with
  the given width, leaves the width of the state as it was, and takes every other attribute from the
  state. Both empty the current path. [rect]
- D14. `strokeEllipse(in:)` strokes the ellipse inscribed in the rectangle and empties the current
  path. [ell]
- D15. `strokeLineSegments(between:)` begins a new path, adds one separate segment for each pair of
  points, strokes it once and leaves the current path empty. [seg] [Qpath]
- D16. `drawPath(using:)` paints the current path and empties it. `fill` and `eoFill` fill it by
  nonzero winding and by even-odd; `stroke` strokes it; `fillStroke` and `eoFillStroke` fill it under
  the respective rule first and stroke it second. [draw]
- D17. Painting happens only inside the clip [Qpath]. A translucent color is laid over what is there
  as in `CoreGraphics/BitmapContext` ("Normal blend").

## How the probes record

- As in `CoreGraphics/BitmapContext`: an RGBA context, 8 bits per component, device RGB,
  `premultipliedLast`; a sample is the four stored bytes of a pixel, each divided by 255, recorded
  with the kind `.sample`. The first row in memory is the topmost (its U1). User space has y upward.
- The center of a sampled pixel keeps at least 1.5 points from every edge of **every** candidate
  outline, not just of the expected one. The widths below (8 to 32) are chosen for that. The only
  exceptions are U2 and U3, whose lines are thinner than that distance.
- Each probe takes samples inside and outside. Colors have unequal red, green and blue.
- Positions below are offsets in points: `S` is the start of a line that runs to the right, `V` a
  vertex, `w` the line width. The author places them so that the samples fall on pixel centers (or
  as near as the margins allow) and nothing needed leaves the bitmap.

## Unspecified: confirm with a probe

The arithmetic is on the inputs and derived here; it is not an oracle result.

State
- U1. The defaults no page gives: the stroke color of a new context (also after only the fill color
  was set), that it has no dash pattern, and the miter limit (U14). To confirm the documented default
  width, cap and join in the same way, scale the CTM by 16: the default width of 1 then covers 16
  device points.
- U2. Width 0 and negative widths. Set 12, then set 0 (and, in another probe, -12), and stroke a
  horizontal line whose y is at the center of a pixel row. At 4 points from the path a sample is
  painted if the call was ignored or the absolute value is taken; on the path's own pixel row a
  sample is painted also if 0 means the thinnest line. Set -20 after 12 to tell the last two apart:
  8 points from the path is inside width 20 and outside width 12. The same for `stroke(_:width:)`
  with 0 and -12 while the state's width is 20. What it does then can differ from the setter.
- U3. Widths below one device pixel (0.25, with width 1 as the control), on a pixel row's center: is
  the stored alpha the share of the pixel covered, or is the line widened to a pixel?
- U4. Save and restore: all of width, cap, join, miter limit, dash and stroke color come back (D3 says
  so; one probe that changes all of them between save and restore confirms it).
- U5. Parameters set after the path was built and before the stroke: the values at the stroke count,
  or those at the time of building. `strokePath()` takes them from the state, with no word on when.

Color and alpha
- U6. RGB components outside 0...1, with alpha 1 and 0.5. (Fills clamp them: `CoreGraphics/BitmapContext` U9.)
- U7. `CGColor` in sRGB and in generic gray, stroked into the DeviceRGB bitmap. (Fills leave the
  numbers as they are: its U11.)
- U8. `setAlpha(_:)` and the alpha of the stroke color: multiplied (0.5 and 0.5 give 0.25), or one of
  them alone. `.copy` as the blend mode with a translucent stroke over an opaque ground: replaced or
  blended.
- U9. A translucent stroke (alpha 0.5) that covers a place more than once within one call: two
  crossing subpaths; one path crossing itself; crossing pairs in `strokeLineSegments(between:)`; two
  coincident segments in opposite directions. Stored alpha is 0.5 if the covered area is a union,
  0.75 if each part is blended, and 0 if opposite directions cancel.
- U10. `fillStroke` with an opaque fill and a translucent stroke, sampled in the outer half of the
  line, the inner half, and the middle of the shape: is the inner half blended over the fill, or
  does the stroke replace it? Again with opaque colors under `setAlpha(0.5)`: the inner half has
  alpha 0.75 if fill and stroke are blended in turn, 0.5 if they form one group.

Caps and joins
- U11. Extent of the caps. With w = 24 and an end at `E` pointing right, the samples `E`+(6, 0),
  `E`+(10, 10) and `E`+(14, 0) are respectively out, out, out for butt; in, out, out for round (the
  second lies 14.1 from `E`, the radius is 12); in, in, out for square. At the start of the line too,
  and on a slanted line, where square follows the direction of the line or the axes.
- U12. Extent of the joins at a right angle with w = 32. From `V` outward, with both outer edges 16
  away: (13.5, 13.5) is in for miter only; (9.5, 9.5) is in for miter and round and out for a bevel
  as [Qpath] describes it, whose edge is the chord x + y = 16; (4.5, 4.5) is in for all three, and out
  if nothing is joined. If `bevel` projected by half the width, as the case page reads, (9.5, 9.5) would be in.
- U13. What the miter length is and the case of equality. For an angle θ between the segments, the
  distance from the inner to the outer corner is w / sin(θ/2), and the distance from the vertex to
  the outer corner is half of that, so a limit L compares with 1 / sin(θ/2) or with half of it.
  Exact input: an apex with the arms going to (28, -21) and (-28, -21) from it has sin(θ/2) = 4/5 and
  the ratio 1.25. With w = 24 the miter's tip is 15 above the apex and the bevel 9.6 above it, so
  the sample 12 above the apex tells them apart. Limits 1.2, 1.25 and 1.3: the documented "greater
  than" makes the first a bevel and the other two a miter; half the ratio makes all three a miter.
- U14. The default miter limit. With w = 12, for the ratios r = 2, 4, 8, 9.5, 10.5, 12 and 16 build an
  apex with sin(θ/2) = 1/r and arms at least 6r + 6 long, and sample on the axis 3r beyond the apex:
  the tip is at 6r, the bevel at 6/r, and the sample keeps 3 from the edges of the miter. The change
  from in to out brackets the limit. If it falls between two ratios that are far apart, add
  ratios between them.
- U15. Miter limits below 1, 0 and negative. At a right angle (ratio 1.414) after setting 10 and then
  the odd value: a bevel if the value is taken, a miter if it is ignored.
- U16. A segment that goes straight back on itself (A to B to A) at B, for each join: the ratio is
  infinite, so a miter should become a bevel with nothing beyond B; does round add its half disc?
  Use w = 24 and the samples of U11 at B.
- U17. The seam of a closed subpath with w = 24 at its starting corner: closed by `closePath()` and, separately, by a line
  back to the start. The outward sample (6, 6) is in for a miter join and out for two butt ends (D5).
  Also a path that is closed by a line **and** then by `closePath()`.

Degenerate paths, with w = 24, for each cap
- U18. A subpath of one `move(to:)` only; `move` and then a line to the same point; `move` and then
  `closePath()`; a pair of equal points in `strokeLineSegments(between:)`. Sample the point itself,
  (6, 0) and (10, 10) from it: nothing, a disc, or a square. Whether the current path is empty
  afterwards, also for the lone `move`.
- U19. `strokePath()`, `drawPath(using:)` in each mode, with no path at all: return normally and paint nothing?
- U20. An odd number of points in `strokeLineSegments(between:)`: five points, the last far from the
  others. Sample halfway between the last point and each other point, at the last point, and on the
  two complete segments. One point alone, and an empty array; whether a path built before is
  discarded by the empty array too. If a call ends the process, record only that, with three and four
  points as the bounds.
- U21. Rectangles in `stroke(_:)`, w = 16: negative width and height (standardized as for fills?);
  width 0 and height 24; width and height 0; `.null`. For the flat rectangle sample the middle and 4
  beyond either end. A fill of a flat rectangle paints nothing (`CoreGraphics/BitmapContext` U14);
  its outline still has a length. The same shapes in `strokeEllipse(in:)`.
- U22. Outlines narrower than the line: `stroke(_:)` of an 8 by 8 rectangle and `strokeEllipse(in:)`
  in an 8 by 8 one with w = 24. The inner outline turns inside out; is the center painted? Sample the
  center and 6 from it.

Dashes: a horizontal line from `S`, 64 long, w = 8, butt caps unless said otherwise
- U23. An odd number of lengths. `[16]`: samples at 8, 24, 40, 56 are in, out, in, out if the pattern
  goes on alternating. `[16, 8, 8]`: 40 is out if the second round is inverted, and in if each round
  begins with a painted length. All samples in means that the array was rejected.
- U24. Phase with `[16, 16]`: at 4, 12, 20 and 28 the samples are
  in, in, out, out for 0; out, in, in, out for -8 if it shifts the pattern to the right; in, out,
  out, in if its absolute value is taken. A phase of 40 (longer than the pattern) is like 8 if it
  wraps.
- U25. Lengths of 0: `[0, 16]` with w = 12 and each cap, sampled at 16 and 24 from `S`: dots at 0, 16, 32 for
  round and square, nothing for butt? `[16, 0]`: solid or not. `[0, 0]`: solid, nothing, or the
  earlier pattern kept.
- U26. A negative length, `[16, -8]`, set after the valid `[8, 24]`: ignored, taken as solid, or
  something else. If a call ends the process, record only that, with `[16, 0]` and `[16, 8]` as the
  bounds.
- U27. Caps on every dash or only on the ends of the path: `[16, 32]` with w = 16, sampled 4 beyond the end
  of the first dash.
- U28. Does each subpath begin the pattern anew? `[16, 16]`, a first subpath 24 long and then a second
  one, sampled at 4 and 20 from its start: in, out if it begins anew; out, in if the first one's
  remainder goes on. The same for the pairs of `strokeLineSegments(between:)`.
- U29. A dash that passes a corner, `[32, 16]` with the corner 24 from the start and w = 16: outward
  (6, 6) is in if the join is drawn inside a dash. A corner that falls into a gap: out.
- U30. The seam of a closed dashed square. Side 64, `[64, 32]`, w = 16: the last dash ends where the
  first one begins. Outward (6, 6) at the starting corner is in if the two are joined, out if each
  has its butt cap.
- U31. Where the pattern begins and which way it runs on a rectangle and an ellipse. The fill probes
  found counterclockwise outlines (`CoreGraphics/BitmapContext` U25) but could not show the starting
  point. `stroke(_:)` of a square with side 48, w = 8, `[30, 1000]`: of the eight points on the
  outline 10 away from a corner, those painted name the corner and the direction. `strokeEllipse(in:)`
  of a circle of radius 20, w = 8, with a first dash of 20.94 (60 degrees) and a gap of 1000: the points at 20,
  70, 110, 160, 200, 250, 290 and 340 degrees do the same for the four axis points. The same patterns
  on `addRect(_:)` and `addEllipse(in:)` with `strokePath()` show whether the shortcuts match them.

Transformations and clips
- U32. A path built under one CTM and stroked under another. Points are fixed when added
  (`CoreGraphics/BitmapContext`, "Paths"), the width is in user space: build a line at the identity,
  scale by 4, set w = 4 and stroke. 5 from the path is in if the CTM at the stroke counts (half
  width 8), out if that at building does (2).
- U33. The same for dashes: `[4, 4]` with the CTM scaled by 4 after building. 26 and 38 device points
  from the start are out, in for dashes of 16 and in, out for dashes of 4.
- U34. Unequal scales, `scaleBy(x: 4, y: 1)` with w = 8: a vertical line is 32 device points wide and
  a horizontal one 8 if the line is formed in user space; both are 16 if one mean width is used.
  12 beside the vertical line and 6 above the horizontal one tell. A round cap on the horizontal line
  is then an ellipse: 10 device points beyond its end is in.
- U35. Whether the miter test is done in user or device space. The apex of U13 with `scaleBy(x: 2, y: 1)`
  and limit 1.15: the ratio is 1.25 in user space (bevel) and about 1.07 for the angle seen in
  device space (miter). The sample 12 above the apex tells.
- U36. Rotation and mirroring: the same samples relative to the path, with caps and joins kept on
  their sides; a dash in a mirrored CTM still begins at the start of the path.
- U37. A CTM with a zero scale on one axis when the stroke is painted, the path having been built before: nothing, or a thin line.
- U38. A clip cuts the painted stroke and not the path: with a clip that holds only the middle of a
  line, its cut ends get no caps and a dash pattern still begins at the path's own start. Both for
  `clip(to:)` and for a clip made from an ellipse. A line outside the clip whose width reaches into
  it still paints there.

`drawPath(using:)` and the enumerations
- U39. An open subpath in `fillStroke`: the fill closes it, the stroke leaves the closing side unpainted?
  Sample the closing side on its outer half.
- U40. `eoFillStroke` and `fillStroke` on two nested rectangles of the same direction: the hole
  differs, the stroke does not. `fill`, `eoFill` and `stroke` against `fillPath(using:)` and
  `strokePath()` on the same path. Which attributes each mode ignores: `fill` with a stroke color
  set paints none of it.
- U41. The raw values of all eleven cases, and the result of `init(rawValue:)` for each of 0 to 5, -1
  and `Int32.max` in the three enumerations. No rule generates the numbers, so every case is to be
  recorded (R68).

## Not probed

Each is "Unspecified: confirm with a probe"; the inputs named would settle it.

- `NaN` and infinite widths, limits, phases, lengths and coordinates; `.infinite` in `stroke(_:)`.
- Patterns with a very large number of dashes along a path (a tiny pattern on a long line).
- The pixels on the edges of strokes, and how a circle's inner and outer outline are approximated:
  whole bitmaps as in `CoreGraphics/EdgeCoverage` would settle it.
- Strokes of Bézier curves and arcs added to the context, cusps and tight curves among them.
- Drawing from more than one thread.

## Probe coverage

The compile probes match every `compileProbe` entry in `api-docs/CoreGraphics.json`.
Public behavior probes use the `uNN_` prefix corresponding to U1–U41 above:

| Items | Public observations |
|---|---|
| U1–U5 | Default scaled stroke, explicit and exceptional widths (including the rectangle overload), subpixel coverage, restored attributes, and late-set attributes. |
| U6–U10 | RGB and gray clamping, CGColor sources, alpha product and copy composition, overlap within one stroke, and fill/stroke composition. The `gray_*` probes also cover normal gray, gray over an opaque ground, negative gray with an ordinary alpha, and negative alpha over the opaque ground. |
| U11–U17 | Horizontal and slanted cap extents (including axial and diagonal offsets from the slanted endpoint), right-angle joins, miter threshold and default, unusual limits, reversal and closure seams. |
| U18–U22 | Degenerate paths and segment pairs, with axial and diagonal samples that distinguish an axis-aligned square from a rotated square, empty draw modes, odd and empty point arrays, direct outlines with unusual rectangles, and an outline narrower than its stroke. |
| U23–U31 | Pattern repetition, phases, zero and negative lengths, caps at dash ends, restart across subpaths, corners and seams, and pattern origins on direct and built outlines, sampling both sides of each side midpoint as well as near corners. |
| U32–U38 | Late CTM changes, nonuniform scaling, miter under scaling, rotation, mirroring, singular CTM and rect/path clips with butt-capped dashes and sampled gaps. |
| U39–U41 | Open fill-and-stroke, nested outlines in all five modes with separate fill/stroke references, and the enum raw values, round trips and invalid input checks. |

The holdout set samples cap and join extents, dash phases, direct rectangular and elliptical outlines, and nested outlines in the drawing modes with other inputs. Its individual files are under `conformance/holdout/`. Oracle observations are pending.
