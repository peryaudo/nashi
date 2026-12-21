<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/SolidColorViews

Spec memo for trees of plain `UIView`s with solid background colors, seen two ways: as a structure
and as colors at points away from edges (PROMPT.md §7.6 step 2, a baseline area: nothing under
`Sources/`). "Documented behavior" holds own-words summaries of the cited pages. "Unspecified"
marks what the pages do not say. Only statements that cite a golden are oracle answers.

State of this memo (2026-12-19): all 476 public probes have oracle goldens. The Linux baseline
reported 0/398 PASS (398 FAIL). The oversized-radius revisions received oracle goldens at
`245120c6e7` and the subsequent sample-removal revision at `978679b8da`.
The target conformance run on 2026-12-19 reported 398/398 public probes passing.
The six nonfinite-radius probes received oracle goldens at `774e41dd67` (U21).
The subsequent target conformance run reported 404/404 public probes passing.
The twenty empty-bounds and extreme finite-radius probes received oracle goldens at `333a48d3b8` (U22–U23).
The target conformance run for these additions reported 424/424 public probes passing.
The radius-range refinement probes have oracle goldens (U24). The target run
reported 441/460 PASS (19 FAIL), with all 398 baseline probes passing. After
correcting rectangular fills for finite negative radii beyond Float range,
the target reported 444/460 PASS (16 FAIL). With U25 the target reported
460/476 PASS (16 FAIL), including all sixteen new ordinary-radius probes. The remaining
failures involve extreme positive finite radii and are recorded in
[known gaps](../../known-gaps/UIKit/SolidColorViews.md).

## Sources

Read 2026-12-18, one page at a time, reference pages in their DocC data form. `V` stands for
`https://developer.apple.com/documentation/uikit/uiview`, `L` for
`https://developer.apple.com/documentation/quartzcore/calayer`, `A` for
`https://developer.apple.com/documentation/corefoundation/cgaffinetransform`, `G` for
`https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide`.

| Tag | Page |
|---|---|
| [init] | V/init(frame:) |
| [frame] [bounds] [center] | V/frame, V/bounds, V/center |
| [bg] | V/backgroundcolor |
| [alpha] | V/alpha |
| [hidden] | V/ishidden |
| [clips] | V/clipstobounds |
| [tf] | V/transform |
| [subs] | V/subviews |
| [add] | V/addsubview(_:) |
| [insAt] | V/insertsubview(_:at:) |
| [front] [back] | V/bringsubviewtofront(_:), V/sendsubviewtoback(_:) |
| [opaque] | V/isopaque |
| [render] | L/render(in:) |
| [radius] | L/cornerradius |
| [masks] | L/maskstobounds |
| [opacity] | L/opacity |
| [group] | L/allowsgroupopacity |
| [color] | https://developer.apple.com/documentation/uikit/uicolor/init(red:green:blue:alpha:) |
| [CT] | A/init(rotationangle:), A/rotated(by:), A/scaledby(x:y:), A/translatedby(x:y:), A/concatenating(_:) (declarations only, no text) |
| [Gtree] | G/BuildingaLayerHierarchy/BuildingaLayerHierarchy.html |
| [Gset] | G/SettingUpLayerObjects/SettingUpLayerObjects.html |
| [VP] | https://developer.apple.com/library/archive/documentation/WindowsViews/Conceptual/ViewPG_iPhoneOS/WindowsandViews/WindowsandViews.html |

## Scope

- This area adds no entry to `api-docs`. It observes members together, and each member
  belongs to one other area, which also owns its compile probe: the `UIView` members to
  `UIKit/UIView`, `UIColor` to `UIKit/UIColor`, the layer members and `render(in:)` to
  `QuartzCore/CALayer`, the affine transform to `CoreGraphics/CGAffineTransform`. The class `UIView`
  is already in `api-docs/UIKit.json`, which is what lets a snapshot print its name.
- Public members the probes may use: those in "Sources", `superview`, `layer`, `tintColor` and
  `layer.anchorPoint`. For what a layer stores see [CALayer](../QuartzCore/CALayer.md).
- Not in this area: `zPosition`, 3D and sublayer transforms, borders, shadows, masks,
  `maskedCorners`, `cornerCurve`, gradients, `draw(_:)`, contents, animation, windows, Auto Layout,
  dynamic and system colors, color components outside 0...1, and pixels on or near an edge
  (edges are measured in [EdgeCoverage](../CoreGraphics/EdgeCoverage.md)).

## Documented behavior

Place and order
- D1. View coordinates start at the top left, x to the right and y downward. [VP]
- D2. `frame` is in the superview's coordinates; setting it changes `center` and the size of
  `bounds`. [frame] `bounds` is in the view's own coordinates, with origin (0, 0) at first. [bounds]
- D3. `subviews` runs from back to front. [subs] `addSubview(_:)` appends, and takes the view out
  of another superview first. [add] `insertSubview(_:at:)` accepts 0 up to the number of subviews.
  [insAt] The two move methods put a subview at the end or the beginning of the array.
  [front] [back]
- D4. Of two overlapping siblings the later one is on top. [VP]

Color
- D5. Without a background color (nil, the default) the background is transparent. [bg]
- D6. `UIColor(red:green:blue:alpha:)` makes an extended sRGB color; alpha is limited to 0...1.
  [color]
- D7. Where a subview is partly transparent its content is blended with what is behind it. [VP]

Alpha and hiding
- D8. `alpha` runs from 0 to 1. It changes only the view's own value but fades everything inside,
  subviews included. [alpha] The page gives no rule for a value outside the range; a layer's `opacity`
  clamps. [opacity]
- D9. With group opacity allowed, a layer of opacity below 1 may be composited as one image before
  it is laid over its parent. That is the default for apps linked against the iOS 7 SDK or later,
  unless `UIViewGroupOpacity` in Info.plist says otherwise. [group]
- D10. A hidden view does not appear and neither do its descendants, whose own `isHidden` is
  unchanged. It stays in `subviews`. [hidden]

Transform
- D11. `transform` acts about the anchor point, by default the center, and relative to the
  superview's coordinates. `center` stays valid; `frame` is undefined unless the transform is the
  identity. [tf] [center]
- D12. A transform carries the sublayers along. [Gtree]

Corners and clipping
- D13. `cornerRadius` above 0 rounds the background, on all four corners, in points. Contents are
  cut only with `masksToBounds`. [radius] [Gset]
- D14. `masksToBounds` clips sublayers to the bounds, the corner radius included. Default
  false. [masks] [Gtree]
- D15. `clipsToBounds` clips subviews to the view's bounds. Default false for `UIView`. [clips]

Rendering
- D16. `render(in:)` draws the layer and its sublayers in the layer's own coordinates, from the
  model tree, ignoring animations. An old note says parts of the composition model are left
  out, layers with 3D transforms and masks among them, for OS X 10.5. [render]
- D17. A view marked opaque whose content is translucent has unpredictable results; the property matters
  to views that draw. [opaque] Probes leave `isOpaque` alone.

## Already observed elsewhere

From the goldens under `conformance/goldens/UIKit/Snapshot/`:
- `sample_translucent_child`: a blue child of alpha 0.5 over a red root is recorded as
  `[0.498039, 0, 0.501961, 1]`, at the place its frame says with y downward.
- `sample_offset_bounds`: a root whose only fill has color alpha 0.5 is recorded premultiplied with
  alpha 0.501961, so nothing is behind the root; with bounds origin (11, 13), a child at (36, 20)
  is found at (25, 7) of the bitmap.

## Working model

The following model explains the ordinary interior samples, with the oracle evidence and limits
given under "Oracle answers" below. Historical partially covered pixels outside the bounds
are described there as a separate edge-coverage question. The renderer uses
quarter-circle cubic arcs with the unclamped radius and the nonzero winding fill rule
for the positive finite radii and nonempty bounds sampled in U11–U13, U18 and U25. The sampled
nonfinite behavior is in U21. The same contour can enclose area when a bounds axis is
zero (U22). U24 rules out the finite single-precision range as a sufficient
criterion for drawing a positive radius and observes rectangular coverage for
the tested large negative finite radii. The target uses rectangular backgrounds
for finite nonpositive radii without converting them to Float. For positive
radii it retains the U23 model outside this item's required range.

- A point p of a view's bounds lies in its superview at `center + T(p - a)`, with `T` the transform
  and `a = bounds.origin + anchorPoint * bounds.size`. Apply this once per level up to the root.
- `T(x, y) = (A x + C y + tx, B x + D y + ty)` for the matrix fields a, b, c, d, written here in
  capitals. With y downward a positive rotation angle then turns clockwise on the screen.
- Painting a view: omit hidden subtrees, paint its background over its (rounded) bounds, then its
  subviews from index 0, cut by the bounds path when it clips. Fade the resulting group by the
  clamped rendering opacity and lay it over what is behind, including when rendering the root.
- Laying premultiplied color S over B gives `S + (1 - S.alpha) * B`, for all four components.

## Oracle answers

Each probe name below refers to its public JSON golden in
`conformance/goldens/UIKit/SolidColorViews/`. The original questions and discriminating inputs
follow the answers.

| Id | Observed answer and evidence |
|---|---|
| U1 | Group opacity. `alpha_group_3` gives blue over white at parent alpha 0.5 as `[0.498039, 0.498039, 1, 1]`; `alpha_group_5` gives the same green in the overlap as in the green-only region (a colorless group with two opaque children). `alpha_group_4` also fades the portion of the child outside the parent. |
| U2 | Root opacity counts. `alpha_root_1` records `[0, 0, 0.501961, 0.501961]` inside the blue child and `[0.501961, 0, 0, 0.501961]` in the red background. |
| U3 | Root hiding counts. `hidden_case_5` records all four samples as `[0, 0, 0, 0]`; the descendants remain individually nonhidden in the tree. |
| U4 | `alpha_out_of_range_0` and `alpha_out_of_range_1` store -0.5 and 1.5 respectively in both view alpha and layer opacity. This contradicts the documented opacity clamp in D8 for these assignments. Rendering omits the negative-alpha red child and paints the above-one child fully opaque. |
| U5 | `alpha_nested_4` records `[0.74902, 0.498039, 0.74902, 1]` for the blue child of alpha 0.5 inside the red parent of alpha 0.5 over white. `translucent_view_alpha_0` records `[1, 0.74902, 0.74902, 1]` for red with color alpha and view alpha both 0.5. Both show the quarter weight with group compositing. |
| U6 | For the opaque mid-component color tested, the snapshot and sample both record `[0.2, 0.4, 0.6, 1]` (`color_mid_components`). |
| U7 | `nesting_colorless_1_0` and `nesting_colorless_1_1` have identical samples, with null versus `[0, 0, 0, 0]` for the colorless node in the snapshot. |
| U8 | `order_addSubview_0` moves the red first sibling to the last child slot after blue and green, with red in their overlap. |
| U9 | Positive 90 degrees rotates clockwise in screen coordinates (`transform_rotation_4`, blue marker root frame `[57, 28, 12, 16]`). In the chained transform methods, the last operation acts on a point first. `transform_composition_0` and `_2` record translation `(12, 9)` and `(18, 6.75)` respectively for translation then scale and scale then translation. `_1` and `_4` record `(12, 9)` and `(5.892305, 13.794229)` for the rotation pair. `_3` and `_5` distinguish the scale/rotation matrices, and `_6` and `_7` distinguish the triple matrices. |
| U10 | `transform_scale_8`, `_9`, `_10` leave all sampled pixels white, with parent frames `[57, 30, 0, 32]`, `[35, 46, 44, 0]`, `[57, 46, 0, 0]` respectively. Descendant root frames collapse along the same axes. |
| U11 | Unclamped radii are stored and have a nonmonotonic effect on the background. See "Large radii" below and the 33 `large_radius_*_background` goldens. |
| U12 | `radius_background_15` stores -12 and paints the four sampled interior corners red, consistent with a rectangular background. |
| U13 | The negative radius permits all sampled interior corners of the blue child and clips the exterior controls (`clip_rounded_5`). The current 33 paired `large_radius_*_clip` goldens agree with their background counterparts at the retained fully covered or empty points. Earlier exterior partial-coverage observations at `245120c6e7` are detailed below. |
| U14 | The two properties read alike. `clip_direction_0` and `clip_control_3` record `[true, true]` with clipping; `clip_mutation_0` and `_1` record `[false, false]` after undoing the setting, with blue outside the bounds. |
| U15 | `clip_colorless_0` and `_1` record identical white outside and blue inside, with both clip properties true, for nil and clear backgrounds respectively. |
| U16 | `clip_offset_rotated` records three blue interior samples and six white exterior samples with bounds origin `(10, 7)` and rotation 30 degrees; the clip follows the transformed bounds. The `clip_bounds_origin_0` through `_2` cases test offset bounds without rotation. |
| U17 | `clip_intersection_0` records green in the common interior and red or white elsewhere; `_1` records only red and white when the two clips are disjoint. |
| U18 | `radius_root_12` records opaque white at the center and zero RGBA at each sampled corner. |
| U19 | The source-over model reproduces the 4, 5, 6 and 8 overlap samples within 2/255 per component. `translucent_stack_4`, `_5`, `_6`, `_8` give RGB `(0.623529, 0.309804, 0.184314)`, `(0.309804, 0.152941, 0.592157)`, `(0.152941, 0.576471, 0.294118)`, `(0.286275, 0.141176, 0.572549)` with alpha 1. |
| U20 | The transformed frame matches the axis-aligned bounding rectangle in the observed examples, including `transform_rotation_4` (`[41, 24, 32, 44]`), `transform_composition_0` (`[36, 43, 66, 24]`) and the singular transforms in U10. D11 still leaves the general transformed-frame contract undefined. |
| U21 | All six `radius_nonfinite_*` goldens preserve the assigned NaN or signed infinity in the getter and tree. The three background-only probes record white at all five points. The `nan_clip` and `positive_infinity_clip` probes record blue at all four points within the overflowing child, including the point outside the parent. `negative_infinity_clip` records blue at the three interior points and white outside. Both clip flags remain true in each case. Positive infinity is an exception to the positive-radius rule in D13–D14. The rendering model omits the background for a nonfinite radius, uses a rectangular clip for negative infinity, and adds no clip for NaN or positive infinity. |
| U22 | All twelve `radius_empty_*` goldens preserve the tested radius. With radius zero, all seven sample points are white for each of the three collapsed bounds shapes, both with and without a clipping child. With radius 32, the first four sampled points are red in the background probes and blue in the clipped-child probes, and the last three are white. This supports retaining the unclamped contour even when a bounds axis is zero. |
| U23 | The eight `radius_extreme_*` goldens preserve the assigned finite radius. At 1000 and 1e6 all eight background samples are red, and the clip samples are blue at the first seven points and red at the last point. At 1e39 and `CGFloat.greatestFiniteMagnitude`, all background samples are white, and clipping gives blue at the first seven points and white at the last point, consistent with the positive-infinity behavior in U21. The model classifies the radius using a single-precision conversion while retaining the original radius for finite contour geometry. The observed values do not locate the transition precisely. |
| U24 | `radius_range_1e8_background` and `radius_range_1e8_clip` retain the filled-background pattern of U23. The paired `radius_range_*` goldens for 1e12, 1e16, 1e17, 1e18, 1e25, 1e37, `float_max`, `float_midpoint_below`, `float_midpoint` and `float_midpoint_above` all have white background samples and seven blue followed by one white clip sample. The background is absent at tested positive radii well within finite Float range. All seven `radius_range_negative_*` pairs record three red followed by five white background samples, and three blue followed by five white clip samples, including `negative_greatest_finite`. The sampled positive transition lies between 1e8 and 1e12, and the tested negative finite radii give rectangular coverage even beyond Float range. |
| U25 | The sixteen `ordinary_radius_*` goldens record binary coverage at their sampled positions, and the current unclamped cubic contour matches them in the target judge. See "Ordinary finite radii" below for the geometries and limits. |

| Id | Question | What tells the answers apart |
|---|---|---|
| U1 | Is a view with `alpha` below 1 blended as a group by `render(in:)`, or is each layer faded alone? | Red parent at 0.5 over a white root, opaque blue child inside. In the child: group (0.5, 0.5, 1), each alone (0.5, 0.25, 0.75). Also two overlapping opaque children of a parent without color. |
| U2 | Does the root's own `alpha` count when the root itself is rendered? | Opaque red root, alpha 0.5: `[0.5, 0, 0, 0.5]` or `[1, 0, 0, 1]`. |
| U3 | Does the root's own `isHidden` count? | Hidden red root with an opaque child: all zero, or the colors. |
| U4 | What do `alpha` -0.5 and 1.5 store and draw? | `alpha` and layer `opacity` in the snapshot (clamped or as given), and the sample. |
| U5 | Does alpha multiply down the levels and with the color's alpha? | 0.5 inside 0.5 over an opaque root: weight 0.25 for the innermost color. |
| U6 | Is the stored color that of the `UIColor`, with no visible conversion between sRGB and the device RGB bitmap? | Opaque colors with middle components such as (0.2, 0.4, 0.6), away from 0 and 1. |
| U7 | Are nil and `.clear` the same when drawn? | Same tree, both values: samples equal, while the snapshot's color is null or four components. |
| U8 | Does `addSubview(_:)` of a present subview move it to the front? | Order of `children` and the color in the overlap. |
| U9 | Which way does a positive angle turn, and in what order do composed transforms act? | A marker child near one corner of a non-square view; unequal scales; both orders of each pair. |
| U10 | What does a scale with a zero factor draw, and what does the snapshot hold? | Samples at the center and where the plain view would be; the recorded frames. |
| U11 | What does a radius above half the shorter side do to the background? | Table "Large radii" below. |
| U12 | What does a negative radius do? | Radius -12: the stored value, and the cut-corner sample. |
| U13 | Does a large or negative radius shape the clip in the same way as the background? | The same samples with a child covering a clipping parent. |
| U14 | Are `clipsToBounds` and `layer.masksToBounds` one value? | Set each, read both, and sample; set one, then undo it through the other. |
| U15 | Does a clipping view without a color, or with a color of alpha 0, still cut its subviews? | Child reaching outside a nil and a `.clear` parent. |
| U16 | Does the clip follow the bounds origin and the transform? | Child reaching outside, parent with a moved bounds origin, then rotated by 30 degrees. |
| U17 | Do nested clips intersect? | Two clipping ancestors that overlap in part, and two that are disjoint. |
| U18 | Does the root's own corner radius leave the bitmap's corner empty? | Cut corner `[0, 0, 0, 0]` or the root's color. |
| U19 | Does a stack of many translucent layers stay within the tolerance of the exact product? | 4 to 8 full overlaps, compared with the working model. |
| U20 | Which frame does the snapshot hold for a transformed view (D11 leaves it undefined)? | Compare with the bounding rectangle rule of the [CALayer memo](../QuartzCore/CALayer.md#frame-reading). |
| U21 | How do NaN and both signed infinities in `cornerRadius` affect background rendering and child clipping (D13–D14)? | For each input, `radius_nonfinite_*_background` and `radius_nonfinite_*_clip` independently record the stored radius, tree and sampled coverage, or expose process termination. The center, near-corner and side-interior points distinguish rectangular, rounded and absent coverage. The exterior point is inside the overflowing child, and the distant point is a root-color control. |
| U22 | Does a positive radius on empty bounds paint any background or admit any child content? | Paired `radius_empty_*_background` and `radius_empty_*_clip` probes use bounds of 60×0, 0×60 and 0×0 with radii 0 and 32. Exterior points on both sides of each collapsed axis distinguish an empty fill or clip from lobes of the unclamped path. The covering child extends 24 points beyond each side. |
| U23 | Does the finite-radius behavior in U11 and U13 continue up to the greatest finite radius, or does it change before the positive-infinity behavior in U21? | Separate `radius_extreme_*_background` and `radius_extreme_*_clip` probes assign 1000, 1e6, 1e39 and `CGFloat.greatestFiniteMagnitude`, recording the stored value and samples well inside and outside 40×40 bounds. The radius above the finite single-precision range helps distinguish a change due to numeric range. |
| U24 | Where does the finite-radius rendering transition occur, and does it apply symmetrically to negative finite radii? | The paired `radius_range_*_background` and `radius_range_*_clip` probes reuse the U23 geometry and sample points at intermediate magnitudes, the greatest finite `Float`, the overflow rounding midpoint and its adjacent `CGFloat` values, and large negative counterparts. The getter, interior and exterior coverage distinguish a stored finite radius with a drawable path, an omitted background with rectangular clipping, and an omitted background with no clip. |
| U25 | Does the ordinary finite radius follow the unclamped nonzero-winding model for both background and clipping at other geometry and fractional radii? | The independent paired samples in "Ordinary finite radii" distinguish clamping, parity, clipping at the original rectangle and additional exterior coverage. |

**Large radii.** Points are in the view's own coordinates. The original candidate answers were
limiting the radius to half the shorter side, cutting each corner independently by its own circle,
or ignoring the radius.

| View | Radii | (1.5, 1.5) | second point |
|---|---|---|---|
| 60×36 | 30, 40, 60 | filled only if ignored | (12.5, 3.5): filled if limited or ignored, empty if as given |
| 36×60 | 30 | the same | (3.5, 12.5): the same |
| 40×40 | 30, 100 | the same | (10.5, 4.5): the same |

The first oracle goldens already rule out the three simple answers as a complete rule.
For 60×36 at radius 60, `radius_background_11` recorded the corner points (1.5, 1.5)
and (3.5, 3.5) as filled but (12.5, 3.5) as empty. At 40×40, radius 100
(`radius_background_14`) recorded every sampled interior point as filled, whereas radius 30
(`radius_background_13`) recorded the corner and (10.5, 4.5) as empty. The expanded public
probes pair background and clipping on square (40×40), wide (60×36), and tall (36×60)
views, at radii 21, 24, 30, 36, 40, 48, 60, 80, 100, 120 and 160. They record a sparse
interior grid at five-point intervals, with separate center and exterior controls.

A candidate model for the binary interior coverage is a nonzero-winding rounded rectangle with
an unclamped positive radius. For bounds of width w and height h and radius r, walk clockwise
from `(r, 0)` to `(w-r, 0)`, then around the quarter-circle centered at `(w-r, r)`, connecting
successive quarter-circles at `(w-r, h-r)`, `(r, h-r)` and `(r, r)` by straight segments, and close.
The segments may reverse direction and the contour may intersect itself when the radius exceeds
half a side. The candidate fills where the winding number is nonzero. Subdividing each arc into
100 segments and counting signed crossings at the pixel centers agrees with all 4,474 interior
samples of the 66 current paired grids at `978679b8da`. It also agrees at the 748 retained
exterior samples. All 5,222 samples in these grids have binary coverage, and the paired background
and clip coverage agrees. In particular, `large_radius_square_120_background` and its clip cover
local `(-2.5, 20.5)`; `large_radius_wide_160_background` and its clip cover `(-2.5, 18.5)`, and
`large_radius_tall_160_background` and its clip cover `(-2.5, 30.5)`. These exterior samples rule
out intersecting the rounded shape with the original rectangular bounds.

**Historical exterior edge coverage.** Ordinary-size radii match the oracle at the retained
interior and exterior positions (U11, U13, U25). The historical partially covered pixels
below pose a separate edge-coverage question. The initial
clearance repair used distance of at least `1 + sqrt(2)/2` points from its arcs and straight
segments, intended to leave one point around the entire pixel. The oracle at `245120c6e7`
showed partial coverage well outside the bounds, where the candidate path has zero winding
and lies several points away. The following are historical public golden observations at that
commit, from the indicated `large_radius_*_background` and paired `large_radius_*_clip` probes.
Coordinates are local to the parent. Background is red over white and the clip contains a blue
child over the red background, so partial clip samples can include both red and blue.

| Pair suffix (shape, radius) | Local point | Background RGBA | Clip RGBA |
|---|---|---|---|
| `square_30` | (-0.5, 0.5) | [1, 0.992157, 0.992157, 1] | [0.992157, 0.992157, 1, 1] |
| `square_36` | (-3.5, 0.5) | [1, 0.941176, 0.941176, 1] | [0.941176, 0.937255, 0.996078, 1] |
| `square_40` | (-4.5, 0.5) | [1, 0.839216, 0.839216, 1] | [0.839216, 0.815686, 0.976471, 1] |
| `wide_48` | (-4.5, 0.5) | [1, 0.988235, 0.988235, 1] | [0.988235, 0.988235, 1, 1] |
| `wide_60` | (-4.5, 0.5) | [1, 0.666667, 0.666667, 1] | [0.666667, 0.592157, 0.92549, 1] |
| `wide_60` | (63.5, 0.5) | [1, 0.623529, 0.623529, 1] | [0.623529, 0.533333, 0.909804, 1] |
| `tall_48` | (0.5, -4.5) | [1, 0.988235, 0.988235, 1] | [0.988235, 0.988235, 1, 1] |
| `tall_60` | (0.5, -4.5) | [1, 0.666667, 0.666667, 1] | [0.666667, 0.592157, 0.92549, 1] |

For example, the wide radius-60 background covers approximately one third of the pixel centered
at local `(-4.5, 0.5)` (canvas `(21.5, 20.5)`), which is wholly outside the original bounds.
At these historical partially covered pixels the clearance calculated from the candidate
path was insufficient to ensure binary coverage.
The next probe revision removed the observed partial-coverage positions in each pair and nearby
samples within `1 + sqrt(2)` points of their centers. The current goldens at `978679b8da` confirm
binary coverage at the retained grid positions, as counted above. The U25 goldens extend
agreement to further interior and exterior positions. The historical partial coverage and
its relation to the antialiased edge remain a separate question.

### Not probed

- Ordinary-size `CALayer.cornerRadius`, with and without `masksToBounds`, matches the oracle
  at the sampled interior and exterior positions (U11, U13, U25). The remaining edge-coverage
  question concerns the fractional RGBA at the historical partially covered pixels above.
  To characterize that edge coverage, scan pixel centers
  across the left and top edges and corners of 40×40 at radii 36 and 40, 60×36 and 36×60 at radii
  48 and 60, including (-4.5, 0.5) and its transposed point. Record the snapshot and RGBA in paired
  background and clipping cases, with a covering child extending beyond the scan. A bounded
  scan can use the existing root and parent origins with the child extending 16 points past
  every side, and the pixel centers from -7.5 through 7.5 on both axes relative to each of the
  four corners (reflect the same offsets about the right and bottom edges). Compare all
  paired RGBA values, including fractional coverage. The background and clip colors in the
  historical goldens above distinguish coverage of the background from coverage of its child.
  This experiment would intentionally sample the contour and its antialiased pixels. It
  requires a separate edge-coverage item with the UIKit/CALayer rendering setup, analogous to
  the deliberate edge measurements in CoreGraphics/EdgeCoverage. R24 and the current item goal
  require points away from edges, and memo recording rule 6 requires one point of clearance
  around the entire pixel. The final paired grids already have full or empty coverage at every
  retained coordinate in the latest goldens, as do all sixteen U25 probes. The separate scan
  would characterize the historical partial coverage and its surrounding antialiased pixels.
  No additional oracle request for SolidColorViews is needed for ordinary-size radius coverage.

### Empty bounds and extreme finite radii (U22–U23)

Both sets use a nonempty opaque root and record the radius getter, view tree and rendered RGBA.
The separate clipping cases record both clip flags and include a blue child extending beyond every
side of the red view. For empty bounds the radius-zero controls use the identical geometry and
sample positions as radius 32. The latter places the near-end samples 4.5 points inside the
candidate lobes along each collapsed axis, with other points far from those lobes. For 0×0 the four
near-origin samples lie in the four quadrants, each 4.5 points away from both axes. These positions
test whether empty bounds suppress the drawing or clipping altogether.

For extreme finite radii the view remains 40×40 on a 160×150 canvas. The sampling includes
the center, two other interior points, points more than 15 points outside the bounds, and a point
outside the covering child. Only the radius changes. No rendering surface or child size grows
with the radius. These samples distinguish continuation of the unclamped winding fill from an
empty background, rectangular clipping, and a clip that admits the entire overflowing child.
All twenty probes returned and recorded binary coverage at every sampled point, as
summarized in U22–U23.

### Radius-range refinement (U24)

The U23 observations bracket the positive transition between 1e6 and 1e39. To test the
single-precision conversion model against earlier loss of coordinate precision or another
limit, the new pairs use 1e8, 1e12, 1e16, 1e17, 1e18, 1e25 and 1e37. The boundary pairs
use `CGFloat(Float.greatestFiniteMagnitude)` and `0x1.ffffffp127` as a `CGFloat`, plus
the latter value's `nextDown` and `nextUp`. The hexadecimal literal is the exact midpoint
between the greatest finite `Float` and 2^128. Its adjacent representable `CGFloat`
values distinguish rounding to a finite float from overflow if the conversion model holds.
The negative pairs use -1e6, -1e18, the negations of all four boundary inputs, and
`-CGFloat.greatestFiniteMagnitude`. The names below and above the midpoint refer to its
magnitude for the negative cases.

The canvas, child dimensions and sample positions remain fixed as in U23. These probes
can distinguish an empty background or path from ordinary rectangular coverage for
negative radii, and compare clipping with the background's coverage independently. The
public goldens establish the sampled behavior in U24 above. The exact positive
transition and general behavior outside ordinary view geometry remain unspecified
and outside the target requirement for this item.

### Ordinary finite radii (U25)

The ordinary-radius review asks whether the unclamped nonzero-winding contour in U11–U13
also accounts for coverage at other finite radii and view sizes. The public
`ordinary_radius_*_background` and `ordinary_radius_*_clip` pairs use the following independent
geometries. Each pair records the radius getter, both clip flags, tree and RGBA at identical
positions. The clip case sets `layer.masksToBounds` on the red parent and places a blue child
36 points beyond each side. The background case leaves clipping disabled and has no child.

| Case | Parent size | Radius |
|---|---|---|
| subhalf | 58×46 | 18.75 |
| short_side | 74×30 | 19.25 |
| long_side | 66×34 | 39.5 |
| tall | 34×78 | 51.25 |
| square | 54×54 | 52.5 |
| wide | 82×42 | 77.5 |
| beyond_both | 43×57 | 93.25 |
| large_square | 78×78 | 117.5 |

The sample selection groups pixel centers by winding number, coverage with the radius limited
to half the shorter side, and position relative to the rectangular bounds. It selects points
with at least 2.5 points of center clearance from the circular candidate contours and original
rectangle sides, including exterior lobe and empty-region controls. Extra exterior corner
samples are at least 3 points from both candidate contours. This leaves more than one point
around the entire pixel for the circular and corresponding cubic candidates at these sizes.
The distant white control is outside the child and both candidate shapes.

Interior points where clamping and unclamped winding differ test the radius limit. Points with
nonzero even winding test the nonzero rule against parity; exterior points with nonzero winding
test whether coverage is intersected with the rectangular bounds. Exterior zero-winding
points near the corners also test the additional coverage suggested by the historical U11–U13
observations. A red background sample and blue clip sample at the same point establish shared
coverage; differences establish distinct background and clipping rules.

All sixteen `ordinary_radius_*_background` and `ordinary_radius_*_clip` goldens record
binary coverage. The target matches all sixteen with the existing unclamped cubic contour
and nonzero-winding fill. These observations extend the sampled domain of U11–U13 to the
eight geometries above, including fractional radii. Ordinary-size corner radii match the
oracle at the interior and exterior sample positions in all sixteen cases, for background
rendering and child clipping alike. The existing renderer satisfies this item's ordinary-radius
coverage requirement. The historical fractional exterior coverage observations above concern
the separate edge-coverage question and remain recorded there.

## How every probe records

1. Make a root `UIView(frame:)` at (0, 0) with its final size, 120×100 unless the case needs
   another. Equal first and final sizes keep autoresizing out.
2. Give the root a fixed `tintColor` such as `.black`, so that the inherited tint in every node is not
   a system color. The default tint belongs to `UIKit/UIView`.
3. Use only the class `UIView`; a subclass of a probe would be recorded as `<private>`.
4. Never transform the root; ProbeKit stops. Transformed views are its descendants.
5. Record `r.snapshot("tree", root, size:)`, then `r.samples("rgba", root, size:, points:)`,
   with the same size. The snapshot has no field for clipping: a probe that sets either clip property also records
   both values of that view with `r.record`.
6. Sample the whole square of a pixel at least 1 point from every edge, arc and slanted side,
   transformed ones included, under each answer the probe is to tell apart. Give points as pixel centers (x.5, y.5).
7. Sample at least one point in each visible region and one where a wrong answer would put color:
   outside a clipped side, in a cut corner, at the untransformed place, under a hidden view.
8. Give regions colors that differ by more than 4/255 in some component, for the expected
   answer and the others; the tolerance is 2/255 per component. Choose layouts with no symmetry that hides an error.
9. Radii are 12 or more where a cut corner is sampled: at radius 12, the pixel centered at
   (1.5, 1.5) is about 2 points from the arc.
10. Make colors with `UIColor(red:green:blue:alpha:)`; fixed names such as `.red` and `.clear` are
    allowed.

## Probe plan

476 public probe sources: the 330 listed below, plus an opaque mid-component color
for U6, a rotated clipping view with a nonzero bounds origin for U16, and 66 paired
large-radius grid probes for U11 and U13, six nonfinite-radius probes for U21, twelve
empty-bounds probes for U22, eight extreme finite-radius probes for U23 and 36 range
refinement probes for U24 and 16 ordinary finite-radius probes for U25.
All 476 have oracle goldens. The latest oversized-radius grids have binary
coverage at all retained points. Sample points are fixed pixel centers chosen to distinguish
the interiors of regions separated by the rectangular, rounded, and transformed outlines,
including possible untransformed placements. The clearance limits of oversized exterior contours
are described above.

The holdout samples nesting, sibling ordering, alpha and hiding, translucent colors,
transforms, corner radii, clipping and the pair/triple interactions from the same public
case families, using a different canvas, root color and positions. The source set is under
`conformance/holdout/`. It also samples nonfinite-radius background and clipped-child coverage
with different geometry and root color, as well as the empty-bounds and extreme finite-radius
background and clipping behaviors, including intermediate, boundary-adjacent and negative
finite radii. A public probe found impossible is replaced in the same family,
so that the area keeps 300 or more.

### N. Nesting (30)

| Cases | Count |
|---|---|
| Chain of 1 to 8 views below the root, each inset by (7, 5) in its parent | 8 |
| Chain of depth 2, 3, 4, 5 where each view lies wholly outside its parent, unclipped | 4 |
| 2 or 3 children, each with 1, 2 or 3 children | 6 |
| Chain of 4 with a colorless view at level 1, 2 or 3, as nil and as `.clear` (U7) | 6 |
| Bounds origin (9, 0), (0, 9), (-9, -7), (10.5, 6.5) on the parent, (9, 7) on the grandparent, (9, 7) on both | 6 |

### O. Order of siblings (30)

| Cases | Count |
|---|---|
| 2, 3, 4, 5 overlapping siblings in order of adding | 4 |
| The six orders of adding three siblings | 6 |
| A fourth view inserted at 0, 1, 2, 3 | 4 |
| Each of three brought to the front; each sent to the back | 6 |
| First, middle, last of three added again (U8) | 3 |
| A child moved to a superview that lies in front; behind | 2 |
| A descendant of depth 2, 3, 4 in an earlier sibling, under a later sibling | 3 |
| 2 and 3 siblings with the same frame | 2 |

### A. `alpha` and hidden views (42)

| Cases | Count |
|---|---|
| One view of alpha 0, 0.1, 0.2, 0.25, 0.4, 0.5, 0.6, 0.75, 0.9, 1 | 10 |
| Parent of alpha 0.25, 0.5, 0.75 with: a child inside; a child outside it; two overlapping children and no color (U1) | 9 |
| Parent and child alpha, each of 0.25, 0.5, 0.75 (U5) | 9 |
| Three levels, 0.5/0.5/0.5 and 0.8/0.5/0.25 | 2 |
| Root alpha 0.25, 0.5, 0.75 (U2) | 3 |
| Alpha -0.5 and 1.5 (U4) | 2 |
| Hidden: leaf, parent, grandparent, middle sibling, hidden then shown, root (U3), hidden with alpha 0.5 | 7 |

### T. Translucent colors (30)

| Cases | Count |
|---|---|
| Color alpha 0.2, 0.4, 0.6, 0.8 over an opaque root; over a root without color | 8 |
| Two overlapping siblings with color alphas (0.25, 0.5), (0.5, 0.5), (0.75, 0.25), in both orders | 6 |
| Three siblings overlapping in all combinations, root opaque or without color | 2 |
| Parent and child with the same three alpha pairs, root opaque or without color | 6 |
| Color alpha and view `alpha`, each of 0.5, 0.8 (U5) | 4 |
| 4, 5, 6, 8 full overlaps of color alpha 0.5, in alternating colors (U19) | 4 |

### X. Transforms (54)

Views are not square and carry a marker child near one corner.

| Cases | Count |
|---|---|
| Translation by (12, 9), (-12, 9), (12, -9), (-12, -9), (10.5, -6.25), and one that takes the view wholly out of its parent | 6 |
| Scale 0.5, 1.5, 2, (2, 0.5), (0.5, 2), (-1, 1), (1, -1), (-1, -1) | 8 |
| Scale (0, 1), (1, 0), (0, 0) (U10) | 3 |
| Rotation by 15, 30, 45, 60, 90, 120, 135, 180, 270, -30, -45, -90 degrees (U9) | 12 |
| Translation, unequal scale, rotation: the six ordered pairs, and two orders of all three (U9) | 8 |
| Translation, scale or rotation on the parent; on the grandparent | 6 |
| On parent and child: both translated, both scaled, both rotated, rotated in scaled, scaled in rotated | 5 |
| Rotation by 90 degrees with `layer.anchorPoint` (0, 0), (1, 0), (0.25, 0.75), (1, 1) | 4 |
| Rotated view whose `bounds` size and `center` are set before, or after, the transform | 2 |

### R. `cornerRadius` without clipping (30)

| Cases | Count |
|---|---|
| 40×40, radius 0, 12, 14, 16, 18, 20 | 6 |
| 60×36, radius 12, 15, 18 | 3 |
| The six rows and radii of "Large radii" (U11) | 6 |
| Radius -12 (U12) | 1 |
| Child covering the corners of a parent of radius 12, 14, 16, 20 | 4 |
| Color alpha 0.5 with radius 12, 16 | 2 |
| 2, 3, 4 nested rounded views | 3 |
| Root of radius 12, 16, 20 (U18) | 3 |
| A sibling showing behind a cut corner; a rounded sibling over another rounded one | 2 |

### M. Clipping (42)

| Cases | Count |
|---|---|
| `clipsToBounds`, child reaching outside at each side, each corner, and all around | 9 |
| The right side, one corner and all around with no clip; the same with `layer.masksToBounds` set (U14) | 6 |
| Child wholly outside, with and without clip | 2 |
| Grandchild reaching outside both: clip on the grandparent, the parent, both, neither | 4 |
| Two nested clips that overlap in part; that are disjoint (U17) | 2 |
| Clipping parent with nil; with `.clear` (U15) | 2 |
| Clipping parent with bounds origin (10, 0), (0, 10), (-10, -10) (U16) | 3 |
| Rounded clip: 40×40 with 12, 14, 16, 20; 60×36 with 30; 40×40 with -12 (U13) | 6 |
| Clip set then unset; set by the layer and unset by the view; set after the children are added (U14) | 3 |
| A sibling before, and one after, a clipping view, both outside its bounds | 2 |
| 2, 3, 4 children reaching outside in different directions | 3 |

### P. Two together (42), and Q. three together (30)

Three probes per row. With a transform, the three are a translation, an unequal scale and a rotation by
30 degrees. Without one, they are three alphas, radii or positions.

| P: pair | Count | Q: triple | Count |
|---|---|---|---|
| `alpha`, transform | 3 | `alpha`, transform, radius | 3 |
| `alpha`, radius | 3 | `alpha`, transform, clip | 3 |
| `alpha`, clip | 3 | `alpha`, radius, clip | 3 |
| translucent color, transform | 3 | translucent color, transform, radius | 3 |
| translucent color, radius | 3 | translucent color, transform, clip | 3 |
| translucent color, clip | 3 | translucent color, radius, clip | 3 |
| transform, radius | 3 | transform, radius, clip | 3 |
| transform, clip (U16) | 3 | `alpha`, translucent color, transform | 3 |
| radius, clip, with children at several corners | 3 | `alpha`, translucent color, clip | 3 |
| order, `alpha` | 3 | order, transform, clip | 3 |
| order, transform | 3 | | |
| order, clip | 3 | | |
| hidden, transform | 3 | | |
| hidden, clip | 3 | | |

Put the features on one view in some probes of a row and on parent and child in others. With a clip,
always include a child that reaches outside. For hidden plus clip, a visible child crosses
the clip boundary and another child is hidden in a distinct position. For the sibling
permutations, use a contrasting palette independent of the simple overlap series. For the
all-around clip, set clipping before adding the child and compare with the later-set case.

## Not probed

- The exact transition between the finite contour and omitted background for enormous radii.
  U24 brackets it between 1e8 and 1e12 for the sampled geometry. This is outside
  the required radius range of the earlier ordinary-radius item. For
  QuartzCore/CornerRadiusExtremes, paired background and overflowing-child
  probes at powers of two between 2^27 and 2^40 would narrow the transition.
  Once adjacent powers differ, sample around the boundary, including adjacent
  Float values and their CGFloat midpoints. Repeat with different bounds sizes,
  bounds origins and context scales to distinguish a radius limit from a
  contour-coordinate or device-space limit. For the clipping-only case, omit
  the parent background and use a child covering the entire bitmap. Include
  a context scaled down by the reciprocal radius, with the child sized to
  cover the fixed bitmap, so a retained enormous contour can be distinguished
  from an omitted clip even when the unscaled contour covers every sample.
- A transform with NaN or infinity. A probe assigning each to a child of an opaque
  root would settle it; the calls may end the process.
- Nonfinite layer opacity is covered by [LayerRender](../QuartzCore/LayerRender.md) U3. UIView alpha
  assignments with nonfinite values have no separate observation here.
- `isOpaque` set by hand with a translucent color (D17): the same tree with both values.
- `layer.allowsGroupOpacity` set to false: the first tree of U1 with both values.
- What the screen shows, as opposed to `render(in:)`: ProbeKit samples only the latter.
