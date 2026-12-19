<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIView

Spec memo for `UIView` as a hierarchy over its layer (PROMPT.md §7.6 step 2, a baseline area: nothing
under `Sources/`). Statements under "Documented behavior" are own-words summaries of the cited pages.
The oracle has not run for this area; "Candidate rules" are Nashi's guesses, each with an open point.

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

## Candidate rules

Derived by Nashi from the pages and, for the layer, from the memo of
[`CALayer`](../QuartzCore/CALayer.md#oracle-answers). Each is an open point below.

- The view stores none of its geometry: `frame`, `bounds`, `center` and `transform` are the layer's `frame`,
  `bounds`, `position` and affine transform, in both directions.
- `alpha`, `isHidden`, `clipsToBounds` and `backgroundColor` are the layer's `opacity`, `isHidden`,
  `masksToBounds` and `backgroundColor`, in both directions.
- The layers of `subviews` are sublayers of the view's layer in the same order, and every change of the
  one list changes the other.
- Conversion between views is the conversion between their layers; nil stands for the window's layer.

## Unspecified: confirm with a probe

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
  `willRemoveSubview(_:)` or the callbacks of the subview come.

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

The lifetime probes drain an autorelease pool before reading a weak reference. The tint default
probe observes the host's standing interface style without changing it. The subclass initializer
probe restores its read counter before returning.

## Not yet answered

The oracle has run for this area. New and repaired probes still need simulator observations,
including the additional boundary calls that may end the process. [tf3] was read only to fix
the scope.

## Ended the process

In the first simulator run (2026-12-18), the following public calls ended the
process with an uncaught exception. They were discarded by the conformance tool.

- V64: addSubview(_:) on a UIView with four immediate children, passing the
  receiver itself, produced an invalid-argument exception. Passing the root
  to its immediate child's addSubview(_:) produced a cycle exception.
  The precondition is that the added view must be neither the receiver nor
  its ancestor. The cycle precondition and distinct-branch probes observe the
  initial hierarchy and a valid neighboring insertion.
- V65: assigning frame or bounds to (NaN, 20, 40, 60), or center to
  (NaN, 20), on a UIView originally made with frame (30, 40, 90, 60) and bounds
  origin (12, -8), produced invalid-geometry exceptions. The second run independently assigned NaN to y, width and height of frame and
  bounds, and to y of center, from the same initial state. The remaining
  rectangle components were (10, 20, 40, 60) and point components (10, 20).
  Each assignment ended the process with an invalid-geometry exception.
  The precondition is that no component of frame, bounds or center may be NaN.
  Each property's before-NaN probe observes the state immediately before the
  rejected calls. The finite-neighbor and finite-all-components probes replace
  the NaN component in the respective first and second run inputs with a finite
  coordinate or size.

The first run also exposed recorder conversion failures for Core Graphics
values. Those probes now explicitly record the components as Swift Double
arrays, retaining the same coordinates and comparison kind.

The second oracle run observed that insertSubview at index -1 left the inserted
view's superview nil and both ordering arrays unchanged. The separate callback
probe recorded no superview-move or did-add callbacks and likewise found no
superview.
