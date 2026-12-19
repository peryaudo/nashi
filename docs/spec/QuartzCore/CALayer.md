<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/CALayer

Spec memo for `CALayer` as a model without animation (PROMPT.md §7.6 step 2, a baseline area: nothing
under `Sources/`). Statements under "Documented behavior" are own-words summaries of the cited pages.
"Candidate rules" is Nashi's own derivation from them, to be checked. No golden exists yet, so
nothing here is an oracle answer.

## Sources

Read 2026-12-18, one page at a time, reference pages in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`L` stands for `https://developer.apple.com/documentation/quartzcore/calayer`, `G` for
`https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide`
(the archived Core Animation Programming Guide).

| Tag | Page |
|---|---|
| [L] | L |
| [init] | L/init() |
| [initL] | L/init(layer:) |
| [frame] | L/frame |
| [bounds] | L/bounds |
| [pos] | L/position |
| [z] | L/zposition |
| [anchor] | L/anchorpoint |
| [anchorZ] | L/anchorpointz |
| [tf] | L/transform |
| [subtf] | L/sublayertransform |
| [aff] | L/affinetransform(), L/setaffinetransform(_:) |
| [subs] | L/sublayers |
| [super] | L/superlayer |
| [add] | L/addsublayer(_:) |
| [remove] | L/removefromsuperlayer() |
| [insAt] | L/insertsublayer(_:at:) |
| [insRel] | L/insertsublayer(_:below:), L/insertsublayer(_:above:) |
| [replace] | L/replacesublayer(_:with:) |
| [hidden] | L/ishidden |
| [opacity] | L/opacity |
| [bg] | L/backgroundcolor |
| [radius] | L/cornerradius |
| [masks] | L/maskstobounds |
| [bw] | L/borderwidth |
| [bc] | L/bordercolor |
| [convP] | L/convert(_:from:)-8kl76, L/convert(_:to:)-7dcke (points) |
| [convR] | L/convert(_:from:)-4kx9l, L/convert(_:to:)-tly5 (rectangles) |
| [T3] | https://developer.apple.com/documentation/quartzcore/catransform3d |
| [T3A] | https://developer.apple.com/documentation/quartzcore/catransform3dgetaffinetransform(_:) |
| [Gbasic] | G/CoreAnimationBasics/CoreAnimationBasics.html |
| [Gtree] | G/BuildingaLayerHierarchy/BuildingaLayerHierarchy.html |
| [Ganim] | G/AnimatableProperties/AnimatableProperties.html |

## Scope

The entries of `api-docs/QuartzCore.json` with `"area": "QuartzCore/CALayer"`: the class, six of its
conformances, `init()`, the geometry properties, the two affine transform methods, the sublayer tree,
seven appearance properties, and the four conversions of points and rectangles.

- `anchorPointZ`, `affineTransform()` and `setAffineTransform(_:)` are not named in the item's goal. They
  are here because the first enters the same matrix as `zPosition`, and the other two are views of `transform`.
- The class entry carries `"membersTranscribed": false`; the members left out are in `docs/known-gaps.md`.
- `CATransform3D` and its functions belong to `QuartzCore/CATransform3D`, `CGAffineTransform` to
  `CoreGraphics/CGAffineTransform`, `CGPoint` and `CGRect` to `CoreGraphics/Geometry`, `CGColor` to
  `CoreGraphics/CGColor`. Probes use them without this area listing them.
- What a property looks like when drawn (the rounded corner, the border, the clip, the order
  by `zPosition`) is for `QuartzCore/LayerRender`. Here only the values held are observed.
- Compile probes: each entry names its probe in `compileProbe`; the names are those the probe author
  is to write. The six conformances share `compile_conformances_CALayer`.
- The class is open to subclassing [initL] and inherits from `NSObject` [L]. The page writes it
  `class CALayer`, and the entry keeps that form.

## Documented behavior

Object
- `init()` is the designated initializer of a layer outside the presentation tree [init].
- The layer an app makes is a model object: it holds the last value set, whatever is animating [Gbasic].
  Setting most of these properties starts an implicit animation in the presentation tree only [Ganim].

Defaults

| Property | Type | Default | Page |
|---|---|---|---|
| `bounds` | `CGRect` | empty rectangle, width and height 0 | [bounds], [Gtree] |
| `position` | `CGPoint` | (0, 0) | [pos], [Gtree] |
| `anchorPoint` | `CGPoint` | (0.5, 0.5) | [anchor] |
| `anchorPointZ` | `CGFloat` | 0 | [anchorZ] |
| `zPosition` | `CGFloat` | 0 | [z] |
| `transform` | `CATransform3D` | identity | [tf] |
| `sublayerTransform` | `CATransform3D` | identity | [subtf] |
| `sublayers` | `[CALayer]?` | nil | [subs] |
| `isHidden` | `Bool` | false | [hidden] |
| `opacity` | `Float` | 1 | [opacity] |
| `backgroundColor` | `CGColor?` | nil | [bg] |
| `cornerRadius` | `CGFloat` | 0 | [radius] |
| `masksToBounds` | `Bool` | false | [masks] |
| `borderWidth` | `CGFloat` | 0 | [bw] |
| `borderColor` | `CGColor?` | opaque black | [bc] |

Geometry
- `bounds` is the layer's rectangle in its own coordinates, in points [bounds].
- `position` is where the anchor point lies, in the superlayer's coordinates [pos].
- `anchorPoint` is in unit coordinates of `bounds`; (0, 0) is the top left corner on iOS and (1, 1) the
  opposite one [anchor], [Gbasic]. Transforms act about it [anchor], [tf]. Moving it without
  moving the layer needs another `position` [Gbasic].
- `anchorPointZ` is a distance in points along the z axis, not a unit coordinate [anchorZ].
- `zPosition` orders layers front to back, higher nearer the viewer. Its range is that of finite
  single-precision numbers [z]. It ranks above the order in `sublayers` when drawing [Gtree].
- `frame` is computed, in the superlayer's coordinates, from `bounds`, `anchorPoint` and `position`.
  Setting it changes `position` and `bounds` to give the rectangle [frame].
- `frame` must not be set while `transform` holds a rotation by anything but a multiple of 90 degrees [frame].
- `transform` applies to the layer and its sublayers; `sublayerTransform` only to the sublayers, typically
  for perspective [Gbasic], [subtf].
- `affineTransform()` is the affine form of `transform`; `setAffineTransform(_:)` sets `transform` from
  one [aff]. For a matrix with no exact affine form the function that converts it promises nothing [T3A].

Tree
- `superlayer` is read-only [super].
- `sublayers` is in back to front order. A layer in an array given to the setter must have no
  superlayer yet [subs].
- `addSublayer(_:)` appends, and makes the array when it was nil [add].
- `insertSublayer(_:at:)` takes a valid 0-based index [insAt].
- `insertSublayer(_:below:)` puts the layer just before the sibling in the array,
  `insertSublayer(_:above:)` just after it. Both raise an exception when the sibling is not a sublayer
  of the receiver [insRel]. The sibling is optional in the declaration; nil is not explained.
- `removeFromSuperlayer()` takes the layer, with its own sublayers, out of its superlayer's list and
  sets its `superlayer` to nil [remove].
- `replaceSublayer(_:with:)` exchanges one for another; with an old layer that is not a sublayer the
  behavior is undefined [replace].
- The guide says that an inserted layer that belongs to another hierarchy leaves it first. It says so beside
  the replacement method [Gtree].

Appearance
- `opacity` lies in 0 to 1 and values outside are clamped [opacity]. The page does not say whether the
  getter shows the clamped value.
- `backgroundColor` and `borderColor` are retained, not copied [bg], [bc].
- `cornerRadius` above 0 rounds the background and the border, and clips the contents only with
  `masksToBounds` [radius]. `masksToBounds` clips to the bounds with the corner radius [masks].
- The border is drawn inside the bounds, above contents and sublayers [bw].

Conversion
- The two layers must share an ancestor [convP], [convR].
- The pages' example has two layers with frame (0, 0, 640, 480), the second then scaled by 0.5 about its
  center. Point (50, 50) of the first is (-220, -140) in the second; rectangle (50, 50, 200, 200) is
  (-220, -140, 400, 400). The example never gives the two a common superlayer.
- With nil for the other layer, `from:` subtracts the origin of the receiver's frame and `to:` adds it.
  The pages say nothing of transforms, of a bounds origin, or of a superlayer in that case.

## Candidate rules

Derived by Nashi; each is an open point below. Products are written in the order in which the maps act on a
point, the first one leftmost. Where `CATransform3D` holds the terms is for `QuartzCore/CATransform3D`.

- The anchor in layer coordinates is `a = bounds.origin + anchorPoint * bounds.size` by component, with
  z = `anchorPointZ`.
- A point of the layer goes to its superlayer by `translate(-a) * transform * translate(position, zPosition)`.
- `frame` is the smallest upright rectangle around the four corners of `bounds` after that map.
- With an identity transform, `frame.origin = position - anchorPoint * bounds.size` and
  `frame.size = bounds.size`; `bounds.origin` cancels out.
- Setting `frame` keeps `bounds.origin`, `anchorPoint` and `transform`, sets `bounds.size` to the size that
  the linear part maps to the given one, and then `position` so that the getter gives the rectangle back.
- The superlayer's `sublayerTransform`, about the superlayer's own anchor, enters the conversion between
  layers but not `frame`.
- Converting goes up from one layer to the common ancestor and down by inverses to the other; a rectangle
  becomes the upright rectangle around its four converted corners.

## Unspecified: confirm with a probe

`.geometry` values compare within one pixel (PROMPT.md §7.3), so inputs must keep the answers named here
at least 1 point apart. Precision questions record with the default kind.

Declarations
- U1. The name `String(reflecting: CALayer.self)` gives, and `NSStringFromClass`.
- U2. Every default of the table on a new layer; for `borderColor` also the color space's name, the
  number of components, each component, and whether two new layers give equal colors. `frame` of a new layer.

Geometry held
- U3. Whether `bounds`, `position`, `anchorPoint`, `zPosition`, `anchorPointZ`, `cornerRadius` and
  `borderWidth` return the `Double` given or the nearest `Float`: set 0.1 and 1.0/3.0 and record the
  bits. `zPosition` with 1e39, which is beyond the documented range: kept, infinite, or clamped.
- U4. `bounds` set with a negative width and height, such as (10, 20, -30, -40): kept, standardized to
  (-20, -20, 30, 40), or with sizes made 0 or positive in place. Then `frame`.
- U5. Whether setting `bounds`, `anchorPoint` or `transform` leaves `position` as it was, and setting
  `position` leaves `bounds`.
- U6. `anchorPoint` outside 0 to 1, such as (-1, 2): kept or clamped.

Frame read
- U7. `frame` for anchors (0, 0), (1, 1), (0.25, 0.75) and (-1, 2), with a bounds origin of 0 and of
  (15, -25). The candidate says the bounds origin has no effect.
- U8. `frame` with a scale (2, 0.5), a negative scale, a translation, rotations by 90, 180, 45 and 30
  degrees, and a scale followed by a rotation and the reverse, each with the default anchor and
  with (0.25, 0.75) on bounds of unequal sides. The candidates are the upright rectangle around the
  corners, and the untransformed rectangle.
- U9. `frame` with a rotation about the y axis; the same with a perspective term (`m34 = -1.0/200`) in
  `transform`; and both with `zPosition` 50 and with `anchorPointZ` 20. The candidates: the
  division by w is done or not, and the z terms enter it or not.
- U10. `frame` of a sublayer while the superlayer has a `sublayerTransform` (scale 2), a `transform`, or a
  bounds origin other than 0. The candidate says none of the three has an effect.
- U11. `frame` with a scale of 0 in one axis and in both.

Frame set
- U12. `bounds`, `position` and the `frame` read back after setting `frame` with the anchors of U7, with
  a bounds origin set before: kept, or reset to 0.
- U13. The same with a scale (2, 0.5), a negative scale, a translation, and a rotation by 90 degrees:
  whether `bounds.size` is the given size or the one mapped back through the transform.
- U14. The same with a rotation by 45 and by 30 degrees, which [frame] rules out. Read back what the
  three properties hold. If the runs agree the result is recorded; it is not a promise of the page.
- U15. `frame` set with a negative size, such as (100, 100, -40, -60): standardized first or not.
- U16. `frame` set while the transform scales one axis by 0, so that no size maps to the given one.
  Record finite or not finite apart from the values, with the default kind.
- U17. Setting `frame` before and after a change of `anchorPoint`, and before and after adding the layer
  to a superlayer: the order of the statements matters only for the anchor, by the candidate.

Affine transform
- U18. `transform` after `setAffineTransform(_:)` with six different values, all sixteen fields, and
  `affineTransform()` read back.
- U19. `affineTransform()` for a transform with z terms (a rotation about the y axis, a translation in z, a
  perspective term): the six matching fields, or another answer. The conversion function promises nothing
  here [T3A]; record it only as an observation.

Tree
- U20. `sublayers` after the last sublayer is removed: nil or an empty array. The same after setting
  `[]` and after setting nil, and what `superlayer` of the former sublayers then is.
- U21. The order after adding three layers; after inserting at 0, in the middle and at the count;
  after inserting below and above the first, middle and last.
- U22. `insertSublayer(_:at:)` with an index above the count, such as 10 with two sublayers, and
  `UInt32.max`: appended, or the process ends.
- U23. `insertSublayer(_:below:)` and `(_:above:)` with nil for the sibling: at the back, at the front,
  ignored, or the process ends. The two may differ.
- U24. Adding a layer that is already a sublayer of the receiver: moved to the end, left, or held twice.
  The same for inserting it at a lower and at a higher index, where the index may count before or
  after the removal: from A, B, C, D insert A at 2 gives B, A, C, D or B, C, A, D.
- U25. Inserting a layer below or above itself, and below or above a sibling when it is already in the
  list, on either side of that sibling.
- U26. Adding, inserting and replacing with a layer that has another superlayer: it leaves the old list
  or is held by both. Record both lists and `superlayer`.
- U27. `replaceSublayer(_:with:)`: the new layer's index, the old layer's `superlayer`; with a new layer
  that is already a sublayer before or after the old one; with the same layer for both.
- U28. `replaceSublayer(_:with:)` with an old layer that is not a sublayer, which [replace] leaves undefined:
  nothing happens, the new layer is added, or the process ends.
- U29. Setting `sublayers` to an array that shares layers with the old one, to a reordered one, and to
  one that names a layer twice; and, against [subs], to one with a layer of another superlayer.
- U30. `removeFromSuperlayer()` on a layer with no superlayer, and twice in a row.
- U31. Whether the superlayer keeps its sublayers alive and a sublayer does not keep its superlayer:
  release the only outside reference and read a weak one. Let the autorelease pool drain first.
- U32. Whether the same objects come back from `sublayers` and `superlayer` (`===`), for a
  subclass too, and whether an array read before a change stays as it was.

Appearance held
- U33. `opacity` set to -0.5, 1.5, and 0.1: the getter clamps or keeps. The same for `cornerRadius` and
  `borderWidth` set to -3, and `cornerRadius` larger than half the bounds.
- U34. Whether the color returned is the object given (`===`), with the space and components of an sRGB
  color, a gray one and one with alpha, and `borderColor` after setting nil: nil or black.
- U35. Setting `isHidden`, `masksToBounds` and `opacity` on a superlayer leaves those of its sublayers.

Conversion
- U36. The example of [convP] and [convR] without a common superlayer and with one.
- U37. Point and rectangle between siblings, parent and child, grandparent and grandchild in both
  directions, with positions, anchors and bounds origins other than the defaults.
- U38. The same through a scale, a rotation by 90 and by 30 degrees, and a chain of two transforms.
  For a rectangle under 30 degrees the candidate is the upright rectangle around the corners.
- U39. Through a `sublayerTransform` of the parent, with the parent's anchor at (0.5, 0.5) and at (0, 0): its
  effect tells the point about which it acts (the anchor, the bounds origin, or the zero point).
- U40. With nil, on a layer without a superlayer, on a child, and on a grandchild: whether nil means the
  superlayer's coordinates, the root's coordinates, or the space around the root. Repeat with a scale
  of the layer and with a bounds origin other than 0, where the pages' rule and the full map differ.
- U41. From a layer to itself, and to a layer in an unrelated tree whose root has another `position`.
- U42. Through a rotation about the y axis, a perspective term, `zPosition` and `anchorPointZ`. The
  candidates: z is taken as 0 at each step, or carried along; the way down meets the plane of the
  layer, or only applies the inverse matrix.
- U43. Into a layer with a scale of 0, which has no inverse. Record finite or not finite first.
- U44. A rectangle with a negative size, an empty one, `CGRect.null` and `CGRect.infinite` through an
  identity map and through a translation. The last two are recorded with the default kind.

Each as a probe of its own, since the process may end. If it does, only that fact, the precondition and the
probes that bound it are recorded (R66), and no golden comes of it.
- U45. A sibling that is not a sublayer of the receiver, given to `(_:below:)` and `(_:above:)`
  ([insRel] promises an exception).
- U46. A layer added to itself, and an ancestor added to its descendant.
- U47. NaN and infinity in `position`, `bounds`, `anchorPoint`, `zPosition`, `transform` and `frame`, one
  property and one value for each probe.
- U22, U23 and U28 belong here too.

## Notes for the probes

- Read the layer that was changed, never `presentation()`. No run loop turn is needed for model values. A
  probe that wants no implicit animation makes layers without a delegate and outside any window.
- Subclass only to tell objects apart. Otherwise record an order through a dictionary from object
  identity to a letter; `name` has no entry in this area.
- `CATransform3D` is not a type ProbeKit records: write its sixteen fields as an array of `Double`, in the
  order m11, m12, ..., m44.

## Probe coverage

The compile probes reference the declared types and members, including the shared
conformance constraints. Public model-value probes cover U1–U47, with isolated
calls for invalid tree operations and nonfinite inputs. The singular conversion
and frame cases record finiteness separately from the geometry. Precision probes
record the bit patterns of the stored values.

The holdout coverage in `conformance/holdout/` samples frame reading and setting,
geometry precision, tree ordering and mutation, appearance storage and independence,
and point and rectangle conversion with other inputs. The public probes exercise
the same behaviors. Supplemental probes await the oracle.

## Ended the process

In oracle request 001797650712010-fb874a13, these calls on a model CALayer terminated the host:

- `layer.addSublayer(layer)`, with a new detached receiver. The inserted
  layer must differ from the receiver. The boundary probe observes the
  detached receiver and then inserts a distinct new layer.
- `b.addSublayer(a)`, where `a` is the superlayer of `b`. Inserting a
  layer must not create a cycle in the tree. The boundary probe builds
  an acyclic chain and observes its links.
- `parent.replaceSublayer(d, with: b)`, where the receiver's children
  are A, B, C and D is detached. The old layer must be a child of the
  receiver. The boundary probe observes the detached candidate and
  replaces a current child instead.

The three failing calls were discarded with the conformance tool. Other
crashes in this request were caused by the recorder's handling of native
geometry and CGFloat values. The repaired probes explicitly record Double
components of the same values. The compiler also required typed nonfinite
literals and separately typed matrix arrays. Those repaired sources and the
new boundary probes were subsequently submitted to the oracle.

Oracle request 001797651150908-37ebef9d also ended the process for these setters, each on a freshly initialized
model CALayer with zero bounds and position and identity transform:

- `bounds = CGRect(x: 5, y: 6, width: CGFloat.nan, height: 40)`.
  Bounds components must contain no NaN.
- `position = CGPoint(x: CGFloat.nan, y: 20)`.
  Position components must contain no NaN.
- `frame = CGRect(x: CGFloat.nan, y: 20, width: 40, height: 50)`.
  The derived position must contain no NaN.

The probes were discarded. New public probes observe the state immediately
before the setters and make the same assignments with zero in place of NaN.
The separate infinity probes already have oracle goldens.

## Supplemental observations pending Oracle

U31: The original lifetime goldens report that weak references survive the
pool drain even after removal or release of the outside reference. This
establishes survival only, with the pending implicit transaction among the
possible holders. The new lifetime probes record before and after draining
an autorelease pool around `CATransaction.flush()` ([API reference](https://developer.apple.com/documentation/quartzcore/catransaction/flush())). The standalone weak
control checks survival without hierarchy mutations. The attached child's
survival after a flush tests ownership during attachment. Its survival after
removal and a second flush tests retention beyond attachment. The separate
parent observation tests parent survival while only the child is held
externally. The link records distinguish survival with a parent-child
relationship from survival after detachment. These observations can bound
transaction-related retention; a surviving weak reference alone does not
identify an owner.

U9 and U42: The original depth probes assign m34 to a rotation matrix;
the w term is then constant across the input plane. New frame and bidirectional
point and rectangle conversion probes concatenate a y rotation with a separate
perspective matrix, and separately put perspective on the parent sublayer
transform. Both vary child zPosition across zero, positive and negative depths.
Their results will distinguish corner-dependent projection and the effect of
the parent's perspective on a child's frame and conversions.

U3: The signed-limit probe samples both largest finite Float magnitudes,
out-of-range finite values and infinities in both directions.
