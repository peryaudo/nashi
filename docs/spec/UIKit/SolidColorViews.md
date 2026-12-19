<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/SolidColorViews

Spec memo for trees of plain `UIView`s with solid background colors, seen two ways: as a structure
and as colors at points away from edges (PROMPT.md §7.6 step 2, a baseline area: nothing under
`Sources/`). "Documented behavior" holds own-words summaries of the cited pages. "Unspecified"
marks what the pages do not say. Only statements that cite a golden are oracle answers.

State of this memo (2026-12-18): the first public golden set exists. The repairs and expanded large-radius grid probes await a fresh oracle run.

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

A prediction to choose sample points and to tell the open answers apart. It is inferred from the
pages above and is not an oracle answer; the goldens decide.

- A point p of a view's bounds lies in its superview at `center + T(p - a)`, with `T` the transform
  and `a = bounds.origin + anchorPoint * bounds.size`. Apply this once per level up to the root.
- `T(x, y) = (A x + C y + tx, B x + D y + ty)` for the matrix fields a, b, c, d, written here in
  capitals. With y downward a positive rotation angle then turns clockwise on the screen.
- Painting a view: its background over its (rounded) bounds, then its subviews from index 0, cut
  by the bounds when it clips. The result is faded by `alpha` and laid over what is behind.
- Laying premultiplied color S over B gives `S + (1 - S.alpha) * B`, for all four components.

## Unspecified: confirm with probes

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

**Large radii.** Points are in the view's own coordinates. The answers: the radius is limited to half the
shorter side; it is used as given, each corner cut by its own circle; or it is ignored.

| View | Radii | (1.5, 1.5) | second point |
|---|---|---|---|
| 60×36 | 30, 40, 60 | filled only if ignored | (12.5, 3.5): filled if limited or ignored, empty if as given |
| 36×60 | 30 | the same | (3.5, 12.5): the same |
| 40×40 | 30, 100 | the same | (10.5, 4.5): the same |

The first oracle goldens already rule out the three simple answers as a complete rule.
For 60×36 at radius 60, `radius_background_11` recorded the corner points (1.5, 1.5)
and (3.5, 3.5) as filled but (12.5, 3.5) as empty. At 40×40, radius 100
(`radius_background_14`) recorded every sampled interior point as filled, whereas radius 30
(`radius_background_13`) recorded the corner and (10.5, 4.5) as empty. The new public
probes pair background and clipping on square (40×40), wide (60×36), and tall (36×60)
views, at radii 21, 24, 30, 36, 40, 48, 60, 80, 100, 120 and 160. They record a sparse
interior grid with points near the candidate circular contours omitted. Determine the new
contours from the oracle answers before stating a rule, and check sample clearance against
any additional contours those answers reveal. The grid is sampled at five-point intervals,
with separate center and exterior controls.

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

398 public probe sources: the 330 listed below, plus an opaque mid-component color
for U6, a rotated clipping view with a nonzero bounds origin for U16, and 66 paired
large-radius grid probes for U11 and U13. The counts
are source counts; oracle build and runtime results for the revised probes are pending. Sample points are fixed
pixel centers chosen from the interiors of regions separated by the rectangular, rounded,
and transformed outlines, including possible untransformed placements.

The holdout samples nesting, sibling ordering, alpha and hiding, translucent colors,
transforms, corner radii, clipping and the pair/triple interactions from the same public
case families, using a different canvas, root color and positions. The source set is under
`conformance/holdout/`. A public probe found impossible is replaced in the same family,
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

- `alpha`, `cornerRadius` or a transform with NaN or infinity. A probe assigning each to a child of an opaque
  root would settle it; the calls may end the process.
- `isOpaque` set by hand with a translucent color (D17): the same tree with both values.
- `layer.allowsGroupOpacity` set to false: the first tree of U1 with both values.
- What the screen shows, as opposed to `render(in:)`: ProbeKit samples only the latter.
