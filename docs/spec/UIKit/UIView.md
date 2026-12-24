<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIView

Spec memo for `UIView` as a hierarchy over its layer (PROMPT.md §7.6 step 2, a baseline area: nothing
under `Sources/`). Statements under "Documented behavior" are own-words summaries of the cited pages.
The oracle observations of 2026-12-18 are summarized under "Oracle answers".

## Sources

Read 2026-12-18, one page at a time, reference pages in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`V` stands for `https://developer.apple.com/documentation/uikit/uiview`, `P` for
`https://developer.apple.com/library/archive/documentation/WindowsViews/Conceptual/ViewPG_iPhoneOS`
(the archived View Programming Guide for iOS).

| Tag | Page |
|---|---|
| [V] | V |
| [init] | V/init(frame:), V/init() |
| [layer] | V/layer |
| [layerClass] | V/layerclass |
| [bg] | V/backgroundcolor |
| [hidden] | V/ishidden |
| [alpha] | V/alpha |
| [tint] | V/tintcolor |
| [tintCb] | V/tintcolordidchange() |
| [clips] | V/clipstobounds |
| [frame] | V/frame |
| [bounds] | V/bounds |
| [center] | V/center |
| [tf] | V/transform |
| [super] | V/superview |
| [subs] | V/subviews |
| [window] | V/window |
| [add] | V/addsubview(_:) |
| [insAt] | V/insertsubview(_:at:) |
| [insRel] | V/insertsubview(_:abovesubview:), V/insertsubview(_:belowsubview:) |
| [front] | V/bringsubviewtofront(_:) |
| [back] | V/sendsubviewtoback(_:) |
| [exch] | V/exchangesubview(at:withsubviewat:) |
| [remove] | V/removefromsuperview() |
| [desc] | V/isdescendant(of:) |
| [didAdd] | V/didaddsubview(_:) |
| [willRem] | V/willremovesubview(_:) |
| [toSuper] | V/willmove(tosuperview:), V/didmovetosuperview() |
| [toWindow] | V/willmove(towindow:), V/didmovetowindow() |
| [tag] | V/tag |
| [byTag] | V/viewwithtag(_:) |
| [convP] | V/convert(_:to:)-1xizt, V/convert(_:from:)-8neo1 (points) |
| [convR] | V/convert(_:to:)-2kf3d, V/convert(_:from:)-7irzk (rectangles) |
| [anchor] | V/anchorpoint |
| [tf3] | V/transform3d |
| [Win] | https://developer.apple.com/documentation/uikit/uiwindow |
| [Resp] | https://developer.apple.com/documentation/uikit/uiresponder |
| [Pwin] | P/WindowsandViews/WindowsandViews.html |
| [Pcreate] | P/CreatingViews/CreatingViews.html |

## Scope

The entries of `api-docs/UIKit.json` with `"area": "UIKit/UIView"`: the class, six of its conformances,
the two initializers, the layer, the geometry, the subview tree with its callbacks, the appearance
properties the goal names, `tag`, and the four conversions.

- Not named in the goal but here: `init()`, `layer` and `layerClass` (the layer the area is about),
  `tintColorDidChange()` (the callback of `tintColor`), `isDescendant(of:)` and `viewWithTag(_:)` (queries
  of the tree and of `tag`).
- `UIResponder` (the superclass) and `UIWindow` (the type of `window`) have class entries only, since
  `UIView` cannot be declared without them. `UIWindow` is a subclass of `UIView` [Win], `UIResponder` of
  `NSObject` [Resp]. The three class entries carry `"membersTranscribed": false`; what is left out is in
  `docs/known-gaps.md`.
- `UIColor` belongs to `UIKit/UIColor`, `CALayer` to `QuartzCore/CALayer`, `CGAffineTransform` to
  `CoreGraphics/CGAffineTransform`, points and rectangles to `CoreGraphics/Geometry`. Probes use them.
- What a view looks like when drawn is for `UIKit/SolidColorViews`. Here only held values are observed.
- Compile probes: each entry names its probe in `compileProbe`. The six conformances share
  `compile_conformances_UIView`. The compile probes record successful type checking of the declarations.
- The page declares the class `@MainActor` [V]; its members inherit that isolation, and their pages do not
  repeat it. `backgroundColor` is marked `@NSCopying` [bg] and `tintColor` is implicitly unwrapped [tint].
- The pages of many members give no version of introduction; those entries have empty `availability`.

## Documented behavior

Object and layer
- `init(frame:)` is the designated initializer for views made in code; it derives `center` and `bounds`
  from the frame [init]. The page of `init()` has only its declaration.
- Every view has a layer, never nil, whose class is the one `layerClass` gives, and the view is the
  layer's delegate [layer]. `layerClass` is `CALayer` unless overridden, and is read once, early in the
  creation of the view [layerClass].
- Views are used on the main thread; only creating one may be an exception [V].

Defaults

| Property | Type | Default | Page |
|---|---|---|---|
| `backgroundColor` | `UIColor?` | nil, drawn as transparent | [bg] |
| `isHidden` | `Bool` | false | [hidden] |
| `clipsToBounds` | `Bool` | false; some subclasses differ | [clips] |
| `bounds` | `CGRect` | origin (0, 0), size of the frame | [bounds] |
| `transform` | `CGAffineTransform` | identity | [tf] |
| `tag` | `Int` | 0 | [tag] |
| `tintColor` | `UIColor!` | inherited, at the top a color the system defines | [tint] |
| `superview`, `window` | optional | nil when there is none | [super], [window] |

A `UILabel` differs: the labels an app makes with `init(frame:)` answer a clear color in the oracle's recording of
`Tests/XcodeGenRecordingApp` (`recorded-trees.json`), read in a window. Not probed: what a label answers before
it joins a window, and one made by another initializer; a probe reading `UILabel(frame:).backgroundColor` at once
would settle it.

The page of `alpha` names no default [alpha].

Geometry, all in points
- `frame` is the view's rectangle in the superview's coordinates; setting it moves `center` and changes the
  size of `bounds` [frame].
- `bounds` is the rectangle in the view's own coordinates. Changing its size resizes the view around its
  center and changes the size of `frame` [bounds].
- `center` is the center of the frame, in the superview's coordinates. Setting it moves the frame's origin.
  It stays valid under any transform [center].
- `transform` acts about the anchor point, by default the center of the view. The anchor is changed through
  the layer's `anchorPoint` [tf] or the view's own property [anchor].
- Under a transform other than the identity, `frame` is undefined, to be neither read nor set; `center` and
  `bounds` are to be used instead [frame], [tf]. The frames of the subviews remain valid [Pwin].

Tree
- `subviews` holds the immediate subviews, back to front, index 0 at the back [subs].
- `addSubview(_:)` appends [add]. `insertSubview(_:at:)` takes an index from 0 to the number of subviews
  [insAt]. `aboveSubview` puts the view in front of the sibling and `belowSubview` behind it [insRel].
- A view has one superview. Adding or inserting one that has another superview removes it from there first;
  the new superview holds it strongly [add], [insAt], [insRel].
- `bringSubviewToFront(_:)` moves a subview to the end of the array [front], `sendSubviewToBack(_:)` to the
  beginning [back].
- `exchangeSubview(at:withSubviewAt:)` swaps two positions and changes no superview [exch].
- `removeFromSuperview()` unlinks the view from superview and window, and the superview releases it [remove].
- `isDescendant(of:)` is true for the view itself and for a subview at any depth [desc].
- `window` is nil until the view is in a window [window]. For a view on screen the window is the root of the
  tree [Pcreate].

Callbacks; the default implementation of each does nothing, and no page gives an order among them
- `didAddSubview(_:)` goes to the superview after any of the methods that add [didAdd].
- `willRemoveSubview(_:)` goes to the superview when the subview changes superview or leaves [willRem].
- `willMove(toSuperview:)` with the new superview or nil, then `didMoveToSuperview()`, go to the moved
  view [toSuper].
- `willMove(toWindow:)` with the new window or nil, and `didMoveToWindow()`, go to a view whose window
  changes. The page says `window` may be nil in the second, also when the view was just added to a
  superview that is in no window [toWindow].

Appearance
- `alpha` runs from 0 to 1. It changes only the view's own value, though its effect covers the subviews
  [alpha]. What happens to a value outside the range is not said.
- `isHidden` says nothing of the ancestors: a view under a hidden one keeps its own value. A hidden view
  stays in `subviews` [hidden].
- `clipsToBounds` confines the subviews to the view's bounds [clips].
- `tintColor` reads as the first color that is not the default, going up from the view itself. It is dimmed
  when the view's adjustment mode is dimmed. A pattern color raises an exception [tint].
- `tintColorDidChange()` goes to the view whose `tintColor` was changed, and to the subviews that inherit
  the changed color [tintCb].

`tag`
- `viewWithTag(_:)` searches the receiver and all views below it [byTag], depth first and never
  above the receiver [Pcreate].

Conversion
- The coordinates of a view are those of its bounds. The two views must be in the same window [convP], [convR].
- With nil for the other view, the conversion is to or from the window's base coordinates [convP], [convR].
- A rectangle through a rotation becomes the smallest upright rectangle that encloses it [Pcreate].

## Questions posed to the oracle

`.geometry` values compare within one pixel and colors within 1/255 (PROMPT.md §7.3), so inputs must keep the
answers named here further apart than that. Points that ask for bits record the bit pattern as a string
or an integer, because the default kind would accept a `Float` neighbor.

Declarations and creation
- V1. The name `String(reflecting: UIView.self)` gives, and `NSStringFromClass`; the same for
  `UIWindow` and `UIResponder`, and that `UIView.superclass()` is `UIResponder`.
- V2. On a new view from `init()` and from `init(frame:)`: every default of the table, `alpha`, `frame`,
  `center`, `subviews` (empty), and the values its layer holds (`position`, `bounds`, `anchorPoint`,
  `transform`, `opacity`, `isHidden`, `masksToBounds`, `backgroundColor`, `sublayers` nil or empty).
- V3. Whether `init()` of a subclass goes through its `init(frame:)` override, with which rectangle, and how
  often `layerClass` is read while one view is made.
- V4. `init(frame:)` with a negative size, such as (100, 100, -40, -60): the size kept, standardized to
  (60, 40, 40, 60), or made 0 or positive in place. Record `frame`, `bounds` and `center`.
- V5. The class of `layer` for a `layerClass` override, and that `layer` gives the same object each time.

Geometry and the layer
- V6. After setting each of `frame`, `bounds`, `center` and `transform`, the other three and the layer's
  `frame`, `bounds`, `position`, `anchorPoint` and `transform` (sixteen fields). Start from bounds with an
  origin other than 0 and unequal sides.
- V7. The other way: after setting the layer's `frame`, `bounds`, `position` and `transform`, what the view
  answers.
- V8. Whether values such as 0.1 and 1.0/3.0 come back with the same bits in `frame`, `bounds` and `center`,
  or are rounded to a pixel or to `Float`.
- V9. `center` after the layer's `anchorPoint` becomes (0, 0) or (0.25, 0.75): the layer's `position`, or
  the middle of the frame as [center] says. The two differ for every anchor but (0.5, 0.5). The same
  after setting `center` and after setting `frame` with that anchor.
- V10. `frame` read under a scale (2, 0.5), a translation, a negative scale, and rotations by 90, 45 and 30
  degrees: the upright rectangle around the corners, or the untransformed one. The pages promise nothing.
- V11. `frame` set under the same transforms: `bounds`, `center` and the `frame` read back, beside a bare
  `CALayer` given the same values, so that any difference between view and layer shows.
- V12. `bounds` set with a negative size, such as (10, 20, -30, -40), and `frame` with one, such as
  (100, 100, -40, -60).
- V13. `transform` read when the layer holds a transform that is not affine (a rotation about the y axis, a
  translation in z, a perspective term): the six matching fields, the identity, or another answer.
- V14. Setting `transform` on a view whose layer holds such a transform: the other ten fields are reset or kept.
- V15. Changing the size or origin of a superview's `bounds`: whether the subviews' `frame` and `center`
  stay as they are with the default resizing behavior.

Tree order
- V16. The order after adding three views; inserting at 0, in the middle and at the count; and above
  and below the first, middle and last. Beside it, the order of the layer's `sublayers` each time.
- V17. `addSubview(_:)` with a view that is already a subview: moved to the front, or left in place.
- V18. `insertSubview(_:at:)` with a view that is already a subview, at a lower and at a higher index. The
  index may count before or after the removal: from A, B, C, D insert A at 2 gives B, A, C, D or B, C, A, D.
- V19. Inserting a view that is already a subview above and below a sibling, on either side of it.
- V20. Bringing to the front and sending to the back the first, middle and last subview.
- V21. `exchangeSubview` of the first and last of four, of two neighbors, with the indices in the
  reverse order, and of an index with itself.
- V22. Moving a view from one superview to another by each of the four adding methods: both lists,
  `superview`, and both lists of sublayers.
- V23. `removeFromSuperview()` with no superview, twice in a row, and on a view that has subviews of its own.
- V24. A bare layer put into `view.layer` between the layers of two subviews: where the layer of a view then
  added, inserted at 1, inserted above a sibling, brought to the front or sent to the back lands among
  the sublayers. The index may count views or layers.
- V25. Changes behind the view's back: after `sub.layer.removeFromSuperlayer()`, or after the view's
  `layer.sublayers` is reordered, whether `subviews` and `superview` change.
- V26. `layer.zPosition` of a subview changed: `subviews` keeps its order.
- V27. Whether an array read from `subviews` before a change stays as it was, and whether the same objects
  come back from `subviews` and `superview` (`===`).
- V28. Whether the superview keeps a subview alive and a subview does not keep its superview. Release the
  only outside reference, let the autorelease pool drain and flush the pending transaction, then read a
  weak reference. After the superview dies, `superview` of a subview that is still held.
- V29. `isDescendant(of:)` for the view itself, its superview, its grandparent, its own subview, a sibling,
  a view of another tree, and its window.

Callbacks. The instrument is one subclass that overrides all six, logs the name of the view, the name of
the callback and its argument, and, in each, `superview`, `window` and the names in the superview's
`subviews`. That shows the order and whether each comes before or after the change.
- V30. Adding a view to a view in no window: the order across the two views, and whether the window callbacks
  come at all, as [toWindow] says they may.
- V31. Adding a view that has a subview of its own to a view in a window: the order across the levels, and
  whether the window callbacks reach the deeper views before or after the top one.
- V32. Removing that subtree from the window.
- V33. Moving a view between two superviews: in no window, in the same window, and in two windows. Whether
  `willMove(toSuperview:)` comes once with the new superview, or also with nil for the removal.
- V34. Calls that change only the order or nothing: adding a subview again, inserting one at another index,
  bringing to the front, sending to the back, exchanging. Whether any callback comes.
- V35. `removeFromSuperview()` with no superview: no callback, or some.
- V36. What the callbacks receive when the superview is released while it has a subview: whether
  `willRemoveSubview(_:)` or the callbacks of the subview come. For a released window with a retained
  two-level subtree, record the order and arguments of the superview and window callbacks of each
  level and the window properties after release. For a parent with two retained children,
  record the reentrant move of the second child to another view from the first child's
  will-move and did-move callbacks during release.

Appearance and the layer
- V37. `alpha` set to 0.1 and 1.0/3.0, as bits, in the view and in the layer, whose `opacity` is a `Float`:
  the getter gives the `CGFloat` set or the `Float` widened.
- V38. `alpha` set to -0.5 and 1.5: clamped or kept, in the view and in the layer.
- V39. `alpha`, `isHidden` and `clipsToBounds` after the layer's `opacity`, `isHidden` and `masksToBounds`
  are set, and the reverse; and that a superview's values leave those of its subviews alone.
- V40. `backgroundColor`: whether the object set comes back (`===`) or an equal one; the components for an sRGB
  color, a gray one and one with alpha; nil again after a color; and the layer's `backgroundColor` each time.
- V41. `backgroundColor` after the layer's `backgroundColor` is set to a color and to nil.
- V42. `tintColor` of a view in no tree: the components of the color the system defines. Record it
  for a view in no window and for one in a window whose interface style the host leaves alone.
- V43. `tintColor` inherited over one and two levels, from the window, and past a view with its own color;
  after the view is moved to a superview of another tint; after it is removed.
- V44. `tintColor` set to nil: whether the view inherits again. Whether an inherited color and one set
  to an equal value are told apart once the superview's color changes.
- V45. `tintColorDidChange()`: which views of a three-level tree receive it and in what order when the top
  color is set, with a middle view that has its own color; when the same color is set again; when nil
  is set; and when a view is added to, or removed from, a tinted superview. In a window and in none.
  Include attachment of a wholly inherited subtree whose effective tint remains unchanged, directly
  to a window, under an untinted parent already in a window, and under a detached untinted parent.
- V46. `tintColorDidChange()` reached from a hidden view, from one with `alpha` 0, and the `tintColor` it reads
  inside the callback: the new one or the old one.

`tag` and `window`
- V47. `viewWithTag(_:)` with the receiver's own tag; with a tag two levels down; with a tag nobody has;
  with a tag only an ancestor has; and with 0 on a tree of untagged views.
- V48. Which of several matches comes back. With A over B and C in this order, D under B, and the tag on C and
  D, depth first gives D and breadth first gives C. With the tag on two siblings, the first or the last.
- V49. `tag` with a negative value, `Int.max` and `Int.min`.
- V50. A `UIWindow(frame:)` that was never shown: its `isHidden`, its own `window` and `superview`, and the
  `window` of a view one and two levels below it. `window` after the view is removed, and after the top of
  its subtree is removed.

Conversion
- V51. Points and rectangles in both directions between siblings, parent and child, and grandparent and
  grandchild, with frames and bounds origins other than 0, in a window and in none. The pages ask for a
  common window, so trees without one are observations only.
- V52. The same through a scale, a rotation by 90 and by 30 degrees, and a chain of two transforms.
- V53. With nil: for a view in a window whose frame origin and whose bounds origin are not 0 (the window's
  bounds coordinates or the space around the window); for the window itself; and for a view in no window, at
  the root of its tree and two levels down.
- V54. Between views of two windows with different origins, and of two trees in no window: translated, left
  unchanged, or another answer. From a view to itself.
- V55. Beside each group, the same call on the two layers, so that a difference between view and layer shows.
- V56. A point with thirds in it, as bits: unrounded, or rounded to a pixel.
- V57. A rectangle with a negative size, an empty one, `CGRect.null` and `CGRect.infinite`, through a
  translation. The last two are recorded with the default kind.
- V58. Into a view with a scale of 0, which has no inverse. Record finite or not finite first.

Structural snapshots
- V59. Trees that show the rules together, each by `r.snapshot`: three siblings after a reorder; three levels
  with a bounds origin in the middle; a scaled and a rotated view with a subview; a hidden view and one
  with `alpha` over visible subviews; inherited and own `tintColor`; a subclass of `UIView`, whose name is
  not a public one; `clipsToBounds` with a subview that reaches outside.

Each as a probe of its own, since the process may end. If it does, only that fact, the precondition and the
probes that bound it are recorded (R66), and no golden comes of it.
- V60. `insertSubview(_:at:)` with an index above the count, such as 10 with two subviews, and with -1.
- V61. `exchangeSubview` with an index equal to the count, above it, and -1.
- V62. `insertSubview` above and below a view that is not a subview of the receiver, and above itself.
- V63. Bringing to the front and sending to the back a view that is not a subview of the receiver.
- V64. A view added to itself, and an ancestor added to its descendant.
- V65. NaN and infinity in `frame`, `bounds`, `center`, `transform` and `alpha`, one property and one value
  for each probe.
- V66. `tintColor` set to a pattern color, for which [tint] promises an exception.

## Notes for the probes

- Only public members, and only those with an entry in `api-docs` of this or another area. The view's own
  `anchorPoint` and `transform3D` have none; go through the layer.
- A subclass that overrides `init(frame:)` must also write `init(coder:)`, which has no entry here. Give
  stored properties initial values so that the initializers are inherited; V3 is the one probe that needs the
  override, and it needs the coder initializer with it.
- Read the view and its `layer`, never `presentation()`. No run loop turn is needed for model values.
- Make windows with `UIWindow(frame:)` and an explicit frame, do not make them key or visible, and do
  not reach for the host's own window, whose size and contents belong to the device.
- Name views in a log through a property of the probe's subclass or a dictionary by object identity, so
  that `tag` stays free for its own probes.
- The sixteen fields of `CATransform3D` are written as an array of `Double` in the order m11, m12, ..., m44.

## Probe coverage

The public probes are in `conformance/probes/UIKit/UIView/`. Their names identify the property or
operation exercised. Compile probes cover the declarations listed in Scope. Runtime probes cover
creation, layer-backed geometry and appearance, tree ordering and reparenting, callback logs,
tag lookup, window membership, coordinate conversion, snapshots, and the independent dangerous
inputs of V60–V66. The holdout samples the same behaviors with changed inputs, including geometry,
tree ordering, callbacks, appearance, conversions and snapshots.

Additional public probes `viewWithTag_zero_tree` (V47) and `window_leaf_removal`
(V50) distinguish zero-tag lookup through a populated tree and direct leaf removal
from a window hierarchy. Both have recorded oracle answers below.

The lifetime probes drain an autorelease pool before reading a weak reference. The tint default
probe observes the host's standing interface style without changing it. The subclass initializer
probe restores its read counter before returning.

## Oracle answers

Each probe name below identifies a public golden in
`conformance/goldens/UIKit/UIView/<name>.json`. The V-numbers correspond to the questions
above. These observations describe the model values, not rendered pixels.

Layer-backed behavior, confirmed and qualified by the observations below:

- The geometry accessors behave as the layer's frame, bounds, position and affine
  transform in both directions (V6–V14). The records establish observable equivalence.
- The appearance accessors track the layer's opacity, hidden state, masks-to-bounds
  and background color, including the Float precision of opacity and reconstruction
  of UIColor from the layer color (V37–V41).
- View hierarchy operations track the order of the view-backed sublayers, and
  bare layers may occupy positions between them. Direct layer removal and
  reordering change the immediate superview and an unread subviews list, but
  can leave the previously read subviews list and window membership stale
  (V16–V27 and `layer_direct_reparent`).
- For explicit views in a tree, the observed conversions match the corresponding
  layer conversions. For nil, use window bounds coordinates if there is a window
  and identity otherwise, which differs from a layer conversion with nil (V51–V58).

### Creation and geometry

- V1. `class_names`: both Swift and Objective-C names are UIView, UIWindow and
  UIResponder respectively, and the superclass test is true. The compile goldens
  record successful compilation of the declarations and conformances listed in Scope.
- V2. `init_default`, `init_frame`: zero frame for init(), and (30,40,90,60)
  for the explicit frame with bounds (0,0,90,60) and center (75,70).
  Layer geometry agrees, anchor is (0.5,0.5), transform identity, alpha and opacity
  1, hidden and clipping false, both background colors nil, tag zero, zero
  subviews, nil sublayers, superview and window nil. Layer identity and delegate
  tests are true. Tint is covered separately by V42.
- V3. `init_subclass`: the override receives the zero rectangle and the
  layerClass getter is read once.
- V4. `init_negative`: frame (60,40,40,60), bounds (-40,-60,40,60),
  center (80,70). Negative size standardizes the frame and shifts bounds origin.
- V5. `layerClass_override`: the overridden layer class and repeated layer
  identity tests both succeed.
- V6. `frame_setter`, `bounds_setter`, `center_setter`, `transform_setter`:
  all corresponding view and layer fields agree. Frame assignment retains bounds
  origin (12,-8), bounds assignment retains center (75,70), center assignment
  retains bounds, and transform assignment retains center and bounds.
- V7. `frame_layer_setter`, `bounds_layer_setter`, `center_layer_setter`, `transform_layer_setter`:
  setting the corresponding layer properties produces the same records as the V6 view setters.
- V8. `frame_precision`, `bounds_precision`, `center_precision`: bounds and center preserve the
  Double bits of 0.1 and 1/3; the frame's calculated origin has slightly different Double bits
  (4591870180066957824 and 4599676419421066592). No pixel rounding.
- V9. `center_anchor_zero`, `center_anchor_offset`: center is position even with an off-center
  anchor. This qualifies [center]'s midpoint description. Setting center to (40,90) moves the frame
  origin to (40,90) with anchor zero and (17.5,45) with anchor (0.25,0.75). Setting frame
  (17,29,65,85) gives respective centers (17,29) and (33.25,92.75).
- V10. `frame_read_scale`, `frame_read_translation`, `frame_read_reflection`, `frame_read_quarter`,
  `frame_read_diagonal`, `frame_read_sixth`: frame equals the layer's enclosing transformed
  rectangle for all six transforms, including rotations where the documentation leaves frame
  undefined.
- V11. `frame_write_scale`, `frame_write_translation`, `frame_write_reflection`,
  `frame_write_quarter`, `frame_write_diagonal`, `frame_write_sixth`: frame, bounds and position
  agree with the independently set bare CALayer. Under the 45- and 30-degree rotation cases, the
  resulting frame is larger in one or both dimensions than the assigned rectangle.
- V12. `bounds_negative`: assigning (100,80,-40,-60) gives bounds
  (60,20,40,60) and unchanged center. `frame_negative`: assigning negative
  dimensions standardizes the frame to (60,20,40,60), while bounds origin
  remains (12,-8).
- V13. `transform_read_depth`, `transform_read_perspective`, `transform_read_rotation`: each
  non-affine 3D transform tested reads as the identity affine transform.
- V14. `transform_reset_depth`, `transform_reset_perspective`, `transform_reset_rotation`: setting
  affine scale (2,3) replaces the entire matrix with its affine 4-by-4 representation.
- V15. `bounds_child_resize`: child frame (9,17,30,20) and center (24,27)
  remain after the parent's bounds change.

### Tree and lifetime

- V16. `add_order`, `insert_at_zero`, `insert_at_middle`, `insert_at_count`, `insert_above_0`,
  `insert_above_1`, `insert_above_3`, `insert_below_0`, `insert_below_1`, `insert_below_3`: append,
  indexed insertion and relative insertion place the new view in the advertised order, with an
  identical layer order.
- V17. `add_repeat`: adding the first of four again moves it to the end.
- V18. `insert_existing_higher`, `insert_existing_lower`: the index refers
  to the resulting order after removing the existing view. From 1,2,3,4
  the respective results are 2,3,1,4 and 1,4,2,3.
- V19. `insert_existing_above_0`, `insert_existing_above_3`, `insert_existing_below_0`,
  `insert_existing_below_3`: the moved view lands immediately on the requested side of the sibling
  in either direction.
- V20. `front_0`, `front_1`, `front_3`, `back_0`, `back_1`, `back_3`: move to the last or first
  position, respectively, with unchanged order if already there.
- V21. `exchange_0_3`, `exchange_1_2`, `exchange_3_0`, `exchange_2_2`: swaps either order of
  indices; exchanging a position with itself preserves order.
- V22. `reparent_add`, `reparent_at`, `reparent_above`, `reparent_below`: old view array empty, old
  sublayers nil, new superview identity true, both new orders agree.
- V23. `remove_subtree` and `callbacks_remove_detached`: removing twice
  leaves the root detached, descendants still attached to it, and the
  old parent without the removed view or layer. Removing a detached
  view produces no callbacks.
- V24. `mixed_sublayers_add`, `mixed_sublayers_at`, `mixed_sublayers_at_2`, `mixed_sublayers_at_4`,
  `mixed_sublayers_above`, `mixed_sublayers_below`, `mixed_sublayers_front`, `mixed_sublayers_back`
  and `mixed_sublayers_exchange_0_1`, `mixed_sublayers_exchange_0_2`: with initial layers
  1,bare,2,3,4, add appends 5, indexed insertion at 1 puts 5 before bare, above 2 puts 5 immediately
  after 2. Front moves 1 after 4, and back moves 4 before 1. View order omits bare.
  `insertSubview(_:at:)` indexes the complete sublayer array, including bare layers, differing from
  the documented index range of 0 through the number of subviews [insAt]. With the same initial
  order, `mixed_sublayers_at_2` gives layers 1,bare,5,2,3,4 and views 1,5,2,3,4.
  `mixed_sublayers_at_4` gives layers 1,bare,2,3,5,4 and views 1,2,3,5,4. Both indices of
  `exchangeSubview(at:withSubviewAt:)` also count the complete sublayer array, and the exchange can
  move a bare layer. `mixed_sublayers_exchange_0_2` gives layers 2,bare,1,3,4 and views 2,1,3,4.
  `mixed_sublayers_exchange_0_1` gives layers bare,1,2,3,4 and unchanged views 1,2,3,4.
  `insertSubview(_:belowSubview:)` places the inserted layer immediately before the sibling's layer:
  `mixed_sublayers_below` inserts view 5 below view 2, yielding layers 1,bare,5,2,3,4 and views
  1,5,2,3,4.
- V25. `layer_tree_detach`: removing layer 2 removes view 2 from the
  parent's subviews, leaving both arrays at 1,3,4, and the detached
  view's superview is nil. `layer_tree_reorder`:
  reversing layers reverses views while preserving parent identity. These
  probes read the list for the first time after the layer mutation. See
  `layer_direct_reparent` under additional oracle observations for a previously
  read list and window membership.
- V26. `layer_tree_depth`: zPosition change preserves both orders and parent.
- V27. `subviews_copy`: previously read array stays at four elements after
  adding a fifth, with the identity check true.
- V28. `subview_lifetime`: parent retains the child after the outside
  reference is released. `callbacks_parent_release`: the parent is released
  while the child survives, and the child's parent is nil.
- V29. `descendant`: true for self, parent and grandparent; false for the
  inverse descendant query, siblings and an unrelated view.
  `descendant_window`: an attached child is a descendant of its window.

### Callbacks

The event records also identify the observed superview, window and superview
order inside each callback. The pseudonyms below are the probe's view labels.

- V30. `callbacks_add_detached`: child's willSuper(new), child's didSuper,
  parent's didAdd. No window callbacks in this detached setup, despite [toWindow]
  allowing didMoveToWindow in a tree without a window.
- V31. `callbacks_add_subtree`: willWindow on b then c, willSuper on b,
  didWindow on c then b, didSuper on b, didAdd on a. The will callbacks see the
  old window and did callbacks see the new window.
- V32. `callbacks_remove_subtree`: a willRemove, b willSuper(nil), b and c
  willWindow(nil), c and b didWindow, b didSuper. The did callbacks see nil
  window and b has no superview by its didWindow.
- V33. `callbacks_move_detached`, `callbacks_move_same_window`, `callbacks_move_other_window`: old
  parent's willRemove, child's willSuper(new) while still attached to old parent, child's didSuper
  on new parent, new parent's didAdd. Between different windows, child's willWindow precedes
  willRemove and didWindow precedes didSuper. No intermediate willSuper(nil).
- V34. `callbacks_repeat`, `callbacks_insert`: re-adding and indexed reposition produce only didAdd
  on the parent. `callbacks_front`, `callbacks_back`, `callbacks_exchange`: no events.
- V35. `callbacks_remove_detached`: empty event list.
- V36. `callbacks_parent_release`: parent willRemove, child willSuper(nil)
  while parent is still visible, child didSuper with nil parent.
  `callbacks_window_release` records the released window's willRemove, the
  child's willSuper(nil), willWindow(nil) on child then grandchild, didWindow
  on grandchild then child, and the child's didSuper. Both window getters
  already return nil during teardown, even during the will callbacks. The
  child is detached and retains its grandchild after the window dies.
  `callbacks_parent_release_will_reparent_sibling` and
  `callbacks_parent_release_did_reparent_sibling` release a parent with two
  externally retained children A and B, attached in that order. A's guarded
  will-move or did-move callback moves B to another view. Both probes record
  the full callback sequence, B's own callback log, whether the parent
  released, and the final view and layer parents of B. They read the
  destination's subviews before release and immediately after the nested
  move, then compare its subviews and sublayers after release ends. These
  distinguish whether the rest of teardown processes a child which has
  already moved away. Both goldens record ten callbacks, including four on B.
  The nested move sees B still attached to the releasing parent and invokes
  its willRemove callback. The destination contains both its existing child
  and B immediately after the move. Teardown subsequently removes B from
  that destination, invoking its willRemove and B's willSuper(nil) and
  didSuper callbacks. Both retained children end detached, and the
  destination's view and layer lists contain only its original child.

### Appearance

- V37. `alpha_precision`: the view returns Float opacity widened to Double
  (for 0.1, bits 4591870180174331904 versus layer Float bits 1036831949;
  for 1/3, 4599676419600023552 versus 1051372203).
- V38. `alpha_range`: both view and layer preserve -0.5 and 1.5,
  as well as 0 and 1. No clamp on assignment.
- V39. `alpha_layer_view`, `alpha_view_layer`, `isHidden_layer_view`, `isHidden_view_layer`,
  `clipsToBounds_layer_view`, `clipsToBounds_view_layer`: paired view and layer values agree in both
  directions; child retains its own default.
- V40. `backgroundColor_storage`: identity false for both tested colors,
  view reads RGBA (0.2,0.4,0.7,0.6) and (0.35,0.35,0.35,0.8). The gray
  layer color has two components (0.35,0.8); clearing succeeds.
- V41. `backgroundColor_layer`: layer red becomes view red (1,0,0,1);
  layer nil clears view background.
- V42. `tintColor_default`: both detached and attached view values are
  (0,0.533333,1,1) in the observed interface style.
  `tintColor_window_nil` records a nil tint and unsuccessful RGBA extraction
  on creation, a non-nil tint with successful extraction of red (1,0,0,1)
  after assigning red, and nil with unsuccessful extraction again after
  clearing it. The window's descendants still have the default blue fallback
  recorded by `tintColor_default`.
- V43. `tintColor_inheritance`: a descendant inherits window red, then
  middle-view blue, then window red after clearing the middle override,
  green after reparenting, and default blue after removal.
- V44. `tintColor_equal_override`: explicit red remains red when inherited
  tint becomes blue. The nil reset in V43 restores inheritance.
- V45. `tint_callbacks_inherit`, `tint_callbacks_own`, `tint_callbacks_same`, `tint_callbacks_nil`,
  `tint_callbacks_add`, `tint_callbacks_remove`, `tint_callbacks_window`: changing the top color
  notifies a,b,c in preorder unless b overrides, in which case only a is notified. Same-color
  assignment produces no events. Clearing b's override and adding a subtree to a red parent notify
  b,c; removal from that red parent produces no events in the detached setup. The window setup also
  reports a,b,c for the top color change. `tint_callbacks_window_add`: attaching a subtree whose
  root b has explicit green tint notifies only c, which reads green (0,1,0,1).
  `tint_callbacks_window_add_inherited`: attaching a subtree inheriting its red parent's tint
  notifies b then c, both reading red (1,0,0,1). `tint_callbacks_window_clear`: clearing b's
  explicit green under a red parent notifies b then c, both reading red.
  `tint_callbacks_window_remove`, `tint_callbacks_window_remove_inherited`,
  `tint_callbacks_window_same`: detaching either subtree or assigning the same red again produces no
  callbacks.
  `tint_inherited_equal_attachment_direct_window`,
  `tint_inherited_equal_attachment_nested_window` and
  `tint_inherited_equal_attachment_detached` record no callbacks for attachment
  of a wholly inherited subtree whose effective tint stays the default blue.
  The direct window's own tint yields no RGBA components while its descendants
  retain the default blue. The detached and nested window destinations return
  that blue themselves. V42's `tintColor_window_nil` establishes that the
  unconfigured window's own tint is nil.
- V46. `tint_callbacks_hidden`, `tint_callbacks_transparent`: all a,b,c still receive callbacks and
  read the new blue color during them.

### Tag and window

- V47. `viewWithTag_search`: receiver and deep matches succeed, missing and
  ancestor-only searches return nil, and zero matches the receiver.
  `viewWithTag_zero_tree` finds the receiver, then the child, then the
  grandchild as each shallower view gets a nonzero tag. It returns nil
  when no view in the tree has tag zero.
- V48. `viewWithTag_duplicates`: depth-first match and first sibling
  match both succeed.
- V49. `tag_range`: -9, -9223372036854775808, 9223372036854775807 and 0
  round-trip in the integer records.
- V50. `window_tree`: a newly constructed window has a nil window property
  before any children are added. It is hidden and has no superview. Children
  one and two levels down report the window and both clear it on subtree
  removal. `window_leaf_removal` shows that removing only the leaf clears
  its window while its parent still reports the window.

### Conversion

- V51. `convert_point_detached`, `convert_point_window`, `convert_rect_detached`,
  `convert_rect_window`: both directions for the three pairs yield identical coordinates in the
  attached and detached setups and agree with explicit layer conversions.
- V52. `convert_point_scaled`, `convert_point_rotated`, `convert_point_chain`,
  `convert_rect_scaled`, `convert_rect_rotated`, `convert_rect_chain`: all observed transformed
  values agree with layer conversions, including the enclosing rectangle dimensions after rotation
  and the chained transforms.
- V53. `convert_point_nil`, `convert_rect_nil`: detached root and descendant return the input in
  either direction. Attached window itself also returns the input; descendants use window bounds
  coordinates. For example the point (17,23) from the attached root gives (57,98) to nil, versus
  layer conversion's (75,121).
- V54. `convert_cross_trees`: point (12,17) gives (59,77) to the other
  detached tree and (-35,-43) from it. Across the two windows the
  corresponding results are (-23,-30) and (47,64). Both self conversions
  return (12,17). All four cross-tree point results agree with layer
  conversion. `convert_rect_cross_trees`: the rectangle (12,17,23,37)
  becomes (59,77,23,37) to the other detached tree and (-35,-43,23,37)
  from it. Across the two windows the corresponding results are
  (-19,-21,23,37) and (43,55,23,37). Both self conversions return the
  input rectangle. All four cross-tree results agree with layer conversion.
- V55. The paired layer records in V51–V54 and V57 establish agreement
  in those explicit conversions and the difference for nil.
- V56. `convert_point_precision`: the converted thirds have Double bit
  strings 13855840291062633814 and 13853260103776119466, preserving
  fractional precision.
- V57. `convert_rect_special`: negative-size rect standardizes to
  (-72,-54,30,40) after conversion, empty to (-52,-34,0,0), null remains
  (+Infinity,+Infinity,0,0) and infinite remains the infinite sentinel.
  All four agree with the layer.
- V58. `convert_point_singular`: conversion into the tested zero-scale
  view returns finite (125,80).

### Snapshots and boundaries

- V59. `snapshot_order` records reordered children, `snapshot_nested`
  the nested root-relative frame (11,21,25,40), `snapshot_transform`
  the scaled grandchild root-frame (19,52,50,20), `snapshot_visibility`
  local hidden/alpha values and unmodified descendants, `snapshot_tint`
  inherited red and explicit blue, `snapshot_subclass` the recorder's
  "<private>" class label, and `snapshot_clips` retains the protruding
  child's structural frame and records both clipsToBounds and layer
  masksToBounds true. These records describe structure rather than rendered
  pixels.
- V60. `boundary_insert_high`: appends at index 10 to four children.
  `boundary_insert_negative`: index -1 leaves both arrays unchanged and
  the candidate's superview nil. `callbacks_insert_negative` also records
  no callbacks. These calls return normally.
- V61. `boundary_exchange_count`, `boundary_exchange_high`, `boundary_exchange_negative`: all return
  normally with both arrays unchanged.
- V62. `boundary_above_foreign`, `boundary_below_foreign`: normally return and append;
  `boundary_above_self` normally returns with unchanged arrays.
- V63. `boundary_front_foreign`, `boundary_back_foreign`: normally return with unchanged arrays.
- V64. See "Ended the process" for cycle and self insertion. The goldens
  `boundary_cycle_precondition` and `boundary_cycle_distinct_branch`
  record the initial hierarchy and successful distinct-branch insertion.
- V65. See "Ended the process" for NaN in frame, bounds and center and either sign of infinity in
  frame width or height. `frame_before_nan`, `bounds_before_nan`, `center_before_nan`,
  `frame_finite_neighbor`, `bounds_finite_neighbor`, `center_finite_neighbor` and
  `frame_finite_all_components`, `bounds_finite_all_components`, `center_finite_all_components`
  record the initial values and valid assignments. All the following returning geometry probes have
  matching view and layer fields.
  - `frame_infinity` and `frame_infinity_x_negative`, `frame_infinity_y_positive`,
    `frame_infinity_y_negative`: either sign of infinity in an origin coordinate returns normally,
    preserving that coordinate and the finite size (40,60). Bounds origin remains (12,-8), bounds
    size becomes (40,60), and center's corresponding coordinate has the same infinity. An infinite
    frame size in either sign instead ends the process.
  - `bounds_infinity` and `bounds_infinity_x_negative`, `bounds_infinity_y_positive`,
    `bounds_infinity_y_negative`: either sign of infinity in a bounds origin coordinate is
    preserved, with finite frame (55,40,40,60) and center (75,70). Unlike frame size, bounds accepts
    infinite width or height. `bounds_infinity_width_positive` gives bounds (10,20,+Infinity,60) and
    frame (-Infinity,40,+Infinity,60). `bounds_infinity_width_negative` gives bounds
    (-Infinity,20,+Infinity,60) and the same frame. `bounds_infinity_height_positive` gives bounds
    (10,20,40,+Infinity) and frame (55,-Infinity,40,+Infinity). `bounds_infinity_height_negative`
    gives bounds (10,-Infinity,40,+Infinity) and the same frame. Center stays (75,70) in all four
    size cases. Negative infinite sizes standardize to positive infinity and shift the bounds origin
    to negative infinity.
  - `center_infinity` and `center_infinity_x_negative`, `center_infinity_y_positive`,
    `center_infinity_y_negative`: either sign of infinity in either center coordinate is preserved
    in that coordinate of both center and frame origin. Bounds remain (12,-8,90,60).
  - `transform_infinity`, `transform_infinity_a_negative` and `transform_infinity_b_positive`,
    `transform_infinity_b_negative`, `transform_infinity_c_positive`,
    `transform_infinity_c_negative`, `transform_infinity_d_positive`,
    `transform_infinity_d_negative`, `transform_infinity_tx_positive`,
    `transform_infinity_tx_negative`, `transform_infinity_ty_positive`,
    `transform_infinity_ty_negative`: each of the six affine components independently preserves both
    signs of infinity in the view getter and layer affine transform. All yield the infinite
    rectangle sentinel for the frame, with unchanged bounds (12,-8,90,60) and center (75,70).
    `transform_nan` and `transform_nan_b`, `transform_nan_c`, `transform_nan_d`, `transform_nan_tx`,
    `transform_nan_ty` similarly preserve NaN in each assigned affine component in the view and
    layer. All yield the infinite rectangle sentinel for the frame, with bounds (12,-8,90,60) and
    center (75,70) unchanged. `alpha_nan` and `alpha_infinity` preserve their respective assigned
    values in the view's alpha. `alpha_infinity_negative` records negative infinity in both the
    view's alpha and the layer's opacity.
- V66. `tint_pattern_boundary`: pattern-color assignment returned normally
  and the getter was non-nil (assigned true), contrary to the exception
  promised by [tint]. Both receiver and descendant effective tint are equal
  to the assigned pattern and to each other.

## Ended the process

In the simulator runs of 2026-12-18 each of the following calls ended the process. No golden comes of
them, and the conformance tool discarded their probes. The named probes have goldens and bound each case.

- V64. `addSubview(_:)` on a view with four subviews, given the receiver itself; and `addSubview(_:)` on a
  subview, given its own superview. Precondition: the view added is neither the receiver nor an ancestor of
  it. Bounding probes: `boundary_cycle_precondition` (the hierarchy before the call) and
  `boundary_cycle_distinct_branch` (a valid insertion beside it).
- V65, NaN. One component of `frame` (x, y, width or height), of `bounds` (the same four) or of `center`
  (x or y) set to NaN, each alone, on a view made with frame (30, 40, 90, 60) and then bounds origin
  (12, -8). Precondition: no component of these three properties is NaN. Bounding probes:
  `frame_before_nan`, `bounds_before_nan`, `center_before_nan` (the state before the call);
  `frame_finite_neighbor`, `bounds_finite_neighbor`, `center_finite_neighbor`, `frame_finite_all_components`,
  `bounds_finite_all_components`, `center_finite_all_components` (finite values in place of the NaN).
- V65, infinity. The width or the height of `frame` set to positive or negative infinity, each alone, with
  origin (10, 20) and the other dimension of (40, 60), on the same view. Precondition: neither dimension of
  `frame` is infinite. Bounding probes: `frame_before_nan`, `frame_finite_all_components`,
  `frame_negative` (finite negative dimensions), and `frame_infinity` (an infinite origin, which returns).

The first run also exposed recorder conversion failures for Core Graphics
values. Those probes now explicitly record the components as Swift Double
arrays, retaining the same coordinates and comparison kind.

## Additional oracle observations

- `AnimationOptions_raw_values` records flags in bits 0–9, curve selectors
  0–3 shifted by 16, transition selectors 1–7 shifted by 20, frame rate
  selectors 7 and 3 shifted by 24 (30 and 60 respectively), and flushUpdates
  at bit 28. `KeyframeAnimationOptions_raw_values` records the shared flags
  at bits 0–5 and 9 and calculation selectors 0–4 shifted by 10.
  `AutoresizingMask_raw_values` records the six flags in bits 0–5 in
  left-margin, width, right-margin, top-margin, height, bottom-margin order.
  Each empty set is zero and each combined set is the bitwise union.
- `ContentMode_raw_values`, `AnimationCurve_raw_values`,
  `AnimationTransition_raw_values`, `SystemAnimation_raw_values` and
  `TintAdjustmentMode_raw_values` record consecutive named values beginning
  at zero, in declaration order. Each initializer returns a value preserving
  its input even for the tested unnamed neighbors (negative one for signed
  types and one above the largest named value). The model uses an integer
  raw-value representation, with named constants, to preserve unnamed values.
- `default_layout_constants` records false for requiresConstraintBasedLayout,
  fitting sizes (0, 0) and (10000, 10000), and noIntrinsicMetric of -1.
  `animation_enabled_state` records true initially, false after disabling and
  true after restoring, with inherited duration zero in all three states.
  Duration within an animation block remains unprobed.
- `layer_direct_reparent` shows that the view's superview tracks the immediate
  backing layer parent, including nil under a bare layer. A previously read
  subviews list remains as it was across direct layer moves. The recorded
  window remains the original window until a view hierarchy operation changes
  it, even when the layer is removed. Direct layer moves emit no callbacks.
  This qualifies V25, whose detached and reordered probes first read the
  subviews list after the layer change. `layer_reparent_lifetime` records the
  view surviving direct and bare-layer moves without external ownership.
- `tint_equal_attachment_detached` and `tint_equal_attachment_window` record
  only the inherited child receiving a callback when the explicitly tinted
  root is attached with the same effective tint. The root and explicitly
  tinted child receive none, and all effective colors remain unchanged.
- `layout_callback_order` records parent then child on first layout, nothing
  on repeated layout, parent only after explicit invalidation or changes to
  either bounds origin or size, child only after child invalidation, and
  parent then child when both are dirty. A subsequent layout is clean.
  `layout_child_with_dirty_parent` records that a child layout request does
  not consume a dirty parent's layout, and when both are dirty it lays out
  only the child, followed by the parent on a later parent request.
  `layout_geometry_invalidation` records no callbacks after an equal bounds
  assignment or frame-origin-only change, and one deferred parent layout after
  a frame-size change. `layout_hierarchy_invalidation` records one deferred
  parent layout after each addition, re-addition (even already frontmost),
  indexed reposition, bring-to-front, send-to-back, exchange and removal, with
  no synchronous callbacks and no callbacks on the repeated clean request.
- `will_move_reparent` records both nested and outer move callbacks. The
  outer destination wins, while the intermediate destination's previously
  read subviews list retains the moved child despite its empty layer list.
  `did_add_remove` records the nested removal and final detachment, and
  `did_add_reorder` records reordering before the outer callback completes,
  with the final view and layer orders agreeing.
  `will_move_add_sibling` records one callback action and final order
  1,2,3,4 in both the view and layer lists, with all members attached. The
  sibling inserted during the callback precedes the incoming view (4).
  `will_move_remove_earlier_sibling` records one callback action and final
  order 2,5,3,4 in both lists. The removed earlier sibling (1) is detached,
  all other members remain attached, and incoming view 5 is below the
  reference view 3. These observations confirm that append and relative
  positions use the destination layer list after the will-move callbacks.
- `view_anchor_layer_roundtrip` and `view_transform3d_layer_roundtrip`
  confirm that assignments through either property representation agree in
  both getters and in frame, bounds and center. The tested noncentral anchors
  shift the frame while preserving position and bounds, and the tested
  non-affine transformations alter the enclosing frame while preserving
  position and bounds.

## Supplemental teardown and conversion observations

- `callbacks_parent_release_will_remove_sibling` records six callbacks.
  A's will-move callback removes B, which sees the releasing parent in
  willSuper and nil in didSuper. B receives no further callbacks; both
  children finish detached. The intermediate parent lists contain only A.
- `callbacks_parent_release_will_reparent_self` records nine callbacks.
  The nested move of A emits the parent's second willRemove, A's
  willSuper(destination), didSuper and the destination's didAdd. There
  is no outer didSuper for A. A remains in the destination's view and
  layer lists, and teardown proceeds to detach B.
- `callbacks_window_release_will_reparent_sibling` and
  `callbacks_window_release_did_reparent_sibling` record sixteen callbacks
  each. The move of B sees its old window getter nil and starts with
  willWindow(destination), then the releasing parent's willRemove and
  B's willSuper(destination). B's didWindow and didSuper both see the
  destination as its window and superview. Teardown then removes B from
  the destination with willRemove, willSuper(nil), willWindow(nil),
  didWindow and didSuper. Both children end detached, their window
  getters nil, and the destination lists retain only its original child.
- V58, `convert_rank_one_affine`: with scale X zero, scale Y two and finite
  translation, point conversion into and out of the singular view gives
  (136,97) and (108,49). Rectangles give (136,91,0,80) and
  (108,43,0,80). These results agree with layer conversions in both
  directions and demonstrate the forward-map behavior for the inverse
  of a singular affine transform.
- V65, `convert_infinite_center` and `convert_nan_affine`: every tested
  UIView point conversion returns the origin of CGRect.infinite and
  every rectangle conversion returns CGRect.infinite. The layer point
  conversions differ: into the infinite-center layer the components
  are negative infinity and NaN, while out of it both are NaN. The
  NaN-affine layer returns two NaNs in both directions. All paired
  layer rectangles return CGRect.infinite.

### Additional V65 point conversion observations

- `convert_point_infinite_center_parent` records all four signed infinite
  center assignments. Every UIView conversion of the finite point into
  or out of the child returns the origin of CGRect.infinite, including
  outward conversions whose layer result contains one infinity and one
  finite coordinate. The outward layer preserves the infinity's axis and
  sign, with Y equal to 37 for an infinite X and X equal to 19 for an
  infinite Y. The inward layer reverses the sign on the infinite axis
  and returns NaN on the other axis.
- `convert_point_nonfinite_input` records all 16 pairs of finite, positive
  infinite, negative infinite and NaN components for a point converted
  between finite siblings or directly from a child to its parent.
  UIView returns the input unchanged whenever either component is positive
  infinity, including when the other coordinate is NaN or negative
  infinity. With no positive infinity, every other tested non-finite input
  returns CGRect.infinite.origin. The finite input follows the ordinary
  coordinate conversion. The layer instead returns two NaNs for all tested
  non-finite sibling inputs. Direct outward layer conversion preserves the
  single signed infinity when the other input component is finite, returning
  NaN on that other axis; the other non-finite inputs yield two NaNs.

## Appearance changes

[Supporting Dark Mode](https://developer.apple.com/documentation/uikit/supporting-dark-mode-in-your-interface) (read
2026-12-23): when the appearance changes the system redraws windows and views, with the new traits in place before it
calls, for a view, `layoutSubviews()`, `draw(_:)`, `updateConstraints()`, `tintColorDidChange()` and
`traitCollectionDidChange(_:)`, and for its controller the layout methods. Colors and catalog images resolve for the
appearance in effect. `UITraitCollection.current` is set for the drawing and layout methods
([UITraitCollection](UITraitCollection.md#current-collection)).

The target does this when a view's effective style changes, by the device's appearance or an override: a view in a
window is marked for layout, and for drawing if it draws, and gets `tintColorDidChange()`; a view out of a window
meanwhile is brought up to date when it is added. A view under its own override, and its subviews, get nothing when the
device changes.

Not probed (a change of the appearance on the simulator, with each method logged, would settle them): the order of the
calls; whether `tintColorDidChange()` comes where the tint resolves to the same color; whether `layoutSubviews()` comes
for a view that reads no trait; the calls of a view that enters a window of another style.
