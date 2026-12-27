<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIScrollView

Spec memo for `UIScrollView` as a view whose bounds origin is the content offset: content size, offset and insets, and
the programmatic change of the offset. Statements under "Documented behavior" are own-words summaries of the cited pages.
Oracle answers for S1–S27 are recorded below.

## Sources

Read 2026-12-19, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`, `S` for `U/uiscrollview`.

| Tag | Page |
|---|---|
| [SV] | S |
| [size] | S/contentsize |
| [offset] | S/contentoffset |
| [setOffset] | S/setcontentoffset(_:animated:) |
| [inset] | S/contentinset |
| [adjusted] | S/adjustedcontentinset |
| [behavior] | S/contentinsetadjustmentbehavior-swift.property |
| [cases] | S/contentinsetadjustmentbehavior-swift.enum, with /automatic, /scrollableaxes, /never, /always |
| [didChange] | S/adjustedcontentinsetdidchange() |
| [animating] | S/isscrollanimating, S/stopscrollingandzooming() |
| [align] | S/contentalignmentpoint |
| [rect] | S/scrollrecttovisible(_:animated:) |
| [delegate] | S/delegate, U/uiscrollviewdelegate |
| [didScroll] | U/uiscrollviewdelegate/scrollviewdidscroll(_:) |
| [didEnd] | U/uiscrollviewdelegate/scrollviewdidendscrollinganimation(_:) |
| [clips] | U/uiview/clipstobounds |
| [safe] | U/uiview/safeareainsets |
| [bounds] | U/uiview/bounds |
| [inherited] | U/uiview/init(frame:), /init(coder:), /isopaque, /layoutsubviews() |
| [insets] | U/uiedgeinsets, with its members |
| [insetsEqual] | U/uiedgeinsetsequaltoedgeinsets(_:_:) |
| [equal] | https://developer.apple.com/documentation/swift/equatable/==(_:_:) |
| [rectInset] | https://developer.apple.com/documentation/corefoundation/cgrect/inset(by:) |
| [toString] | https://developer.apple.com/documentation/foundation/nscoder/string(for:)-26b4z |
| [fromString] | https://developer.apple.com/documentation/foundation/nscoder/uiedgeinsets(for:) |
| [overlay] | https://github.com/apple/swift/blob/swift-5.0-RELEASE/stdlib/public/SDK/UIKit/UIKit.swift (Apple's official OSS) |

The other member pages of `UIScrollView` and of its nested types were read for their declarations only. Each is the `url` of
its entry.

## Scope

- Behavior specified here: `contentSize`, `contentOffset`, `setContentOffset(_:animated:)`, `contentInset`,
  `adjustedContentInset`, `contentInsetAdjustmentBehavior` with its enumeration, `adjustedContentInsetDidChange()`, the
  relation to `bounds`, and `UIEdgeInsets`.
- `api-docs/UIKit.json` holds under `UIKit/UIScrollView` every member the page of the class lists, its nested types with
  their members, its conformances, and `UIEdgeInsets` whole with `UIEdgeInsetsEqualToEdgeInsets(_:_:)`. This area
  implements these types, so it owns their entries (ADR-0186). The members outside the goal trap;
  `docs/known-gaps/UIKit/UIScrollView.md` names them.
- This area owns the one definition of `UIEdgeInsets` among Nashi's modules. Its inventory is what [insets] lists: the two
  initializers, the four fields, `zero`, the eight conformances, the comparison function, and three functions on types of
  other modules, `CGRect.inset(by:)`, `NSCoder.string(for:)` and `NSCoder.uiEdgeInsets(for:)`. The memos of
  `CoreGraphics/Geometry` and `Foundation/NSCoding` leave these three to UIKit because of the type they take or return, so UIKit
  declares them. To it belong the members that carry out the conformances: `init(from:)`, `encode(to:)` and `==(_:_:)`.
  `==(_:_:)` has no page under `UIEdgeInsets`; its entry cites the requirement [equal], and [overlay] shows it public.
- `UIScrollViewDelegate` is declared as a name without members, because `delegate` needs the type. Its entry stands under
  `UIKit/UIScrollViewDelegate`. The public `compile_type_UIScrollViewDelegate` probe confirms that the protocol type
  can be referenced on the oracle and the target. The delegate behavior remains outside this item.
- `UIView.safeAreaInsets` is owned by `UIKit/UIView`, which has its entry. It is declared now because
  `adjustedContentInset` depends on it. How the safe area of the pinned device reaches a view in a window is for
  `UIKit/UIViewController`.

## Declarations

- The class is isolated to the main actor [SV]. It has no page for an initializer: `init(frame:)`, `init()` and
  `init(coder:)` are documented for `UIView` only.
- Nashi's class overrides four members of `UIView`: `init(frame:)`, `init(coder:)`, `isOpaque` and `layoutSubviews()`. Each
  has an entry of its own under `UIScrollView` and this area, with the declaration, the availability and the URL of the
  inherited member's page [inherited]. The page of `UIScrollView` does not list them, so the entries say what
  the subclass offers to a caller, not that Apple's class overrides the member. Any public override added later needs such an
  entry. `init()` is not declared again and has none.
- `delegate` is weak on its page. The Swift declaration computes the property and does not write `weak`; the
  implementation must not retain the delegate.
- The pages give the enumerations an initializer from `Int` and no numbers. The raw values are data of their own: record
  the domain whole for each enumeration. `DecelerationRate` has a `CGFloat` as raw value, also without a number given.
- The pages show `UIEdgeInsets.zero` and the two deceleration rates as `static let`. The trapping declarations are
  computed; the implementation may store them.

## Documented behavior

Content

- D1. `contentSize` is the size of the content in points, (0, 0) at first [size].
- D2. `contentOffset` is the point of the content that lies at the origin of the scroll view, (0, 0) at first [offset].
- D3. Scrolling moves the origin of the scroll view over the content: what is visible is drawn according to the new origin
  [SV]. No page read says in so many words that the origin is that of `bounds`; S3 to S5 are to confirm it.
- D4. The content is clipped to the frame [SV]; `clipsToBounds` is true by default for a scroll view [clips].
- D5. The scroll view draws nothing itself except the indicators [SV].
- D6. The content size is there for the scroll view to know where to stop scrolling [SV]. No page read says that a
  programmatic offset is limited by it.

Changing the offset

- D7. `setContentOffset(_:animated:)` with false changes the offset immediately; with true the change is animated at
  constant velocity [setOffset]. The duration is not given.
- D8. The delegate's `scrollViewDidEndScrollingAnimation(_:)` comes at the end of that method and of
  `scrollRectToVisible(_:animated:)`, only where an animation was requested [didEnd].
- D9. `isScrollAnimating` tells whether a scroll is being animated; `stopScrollingAndZooming()` stops it where it is
  [animating].

Insets

- D10. `contentInset` is an added distance between the content and the edges of the safe area or of the scroll view, in
  points, zero at first [inset].
- D11. `adjustedContentInset` is the sum, edge by edge, of `contentInset` and the part of the safe area insets that the
  adjustment behavior lets in. It is read only [adjusted].
- D12. `contentInsetAdjustmentBehavior` is `automatic` at first [behavior]. `never` adds nothing, `always` adds the whole
  safe area [cases].
- D13. `scrollableAxes` adds top and bottom where the content is higher than the scroll view or `alwaysBounceVertical` is
  true, left and right where the content is wider than the scroll view [cases]. The page does not mention
  `alwaysBounceHorizontal`; see S17.
- D14. `automatic` always adjusts vertically for the content view of a controller shown by a navigation or tab bar
  controller, and adjusts horizontally where the scroll view scrolls horizontally and the safe area is not zero there
  [cases]. What it does outside such a controller is not said; see S16.
- D15. The safe area insets of a view are zero while it is in no hierarchy or not visible [safe]. The simulator retains previously established safe-area insets through detachment and hiding for the plain views and scroll views observed in the answers below.
- D16. `adjustedContentInsetDidChange()` is called on the scroll view when the adjusted insets change [didChange].

Others that touch the goal

- D17. `contentAlignmentPoint`, (0, 0) at first, places content smaller than the frame [align]. At its default it
  asks for the top left corner.
- D18. `delegate` is not retained [delegate]. `scrollViewDidScroll(_:)` is described for a scroll by the user [didScroll];
  the page does not say whether a programmatic change calls it.

Inherited members

- D24. `init(frame:)` is the initializer for a view made in code; a view that comes from a nib goes through `init(coder:)`,
  which takes its attributes from the archive [inherited]. `init(coder:)` traps on the target (the gaps file names it).
- D25. `isOpaque` is true by default and only a hint for drawing; the page tells to set it to false for a view that is not
  fully opaque, and says that it has no effect in the view classes of the system [inherited]. What a scroll view gives back
  after an assignment is not said; see S28.
- D26. `layoutSubviews()` is for subclasses to override and for the system to call; an app asks for it with
  `setNeedsLayout()` or `layoutIfNeeded()` [inherited]. What a scroll view does in it is known only from the oracle
  answers to S20 and S23.

### Edge insets

- D19. `UIEdgeInsets` holds four `CGFloat` values, positive ones shrink a rectangle, negative ones grow it. `init()` and
  `zero` give four zeros [insets].
- D20. Two values are equal when the four fields are equal; `UIEdgeInsetsEqualToEdgeInsets(_:_:)` is the same
  comparison, deprecated in favor of `==` [overlay], [insetsEqual].
- D21. The coded form is an unkeyed container of four `CGFloat` values in the order top, left, bottom, right [overlay].
  The overlay is of Swift 5.0; S22 is to confirm it on the pinned runtime.
- D22. `CGRect.inset(by:)` takes insets and gives a rectangle [rectInset]. Its page has the declaration only. By D19 the
  result is the rectangle with each edge moved inward by its field; S25 asks for the rest.
- D23. `NSCoder.string(for:)` gives the insets as text [toString], and `NSCoder.uiEdgeInsets(for:)` reads such text: braces
  around four numbers in the order top, left, bottom, right, separated by commas in every locale. Text that is not
  well formed gives `zero`. It is meant for text that the first function made [fromString]. The pages do not give the
  spacing, the form of a number, or the limit of what is well formed; see S26 and S27.

## Dragging

A finger moves the content only through a session's live stream ([SessionRequests](../NashiHost/SessionRequests.md)) or
the injected drag of the unit tests; no probe can touch (PROMPT.md §2.3a). An app scenario's `swipe` step drags on the
oracle ([oracle/README.md](../../../oracle/README.md)). `Tests/SwipeApp/recorded-trees.json` and
`Tests/DragDistancesApp/recorded-trees.json` record drags made at 200 points a second with a rest before the lift; the
latter logs where the finger was when offsets and values changed.

- D-drag3. The content goes less far than the finger. A `Form` dragged by 300 points moved by 286.33, a horizontal
  `ScrollView` dragged by 200 by 185.33, and in `DragDistancesApp` drags of 24, 40, 80, 200 and 320 points moved a
  `ScrollView` down by 13.33, 29.33, 69, 185.33 and 305.67 and one across by 13.33, 29.33, 69, 181.67 and 305.67; a
  `UIScrollView` dragged by 40 and 200 moved by 29.33 and 185.33. Slanted drags by (60, -100) and (-100, 40) moved by 89.33
  and 89, along the scroll view's own axis. A drag to the end stops at the end, and a paged `ScrollView` of 300-point pages
  dragged by 200 from its first page rests on the second, by 30 where it was.
- D-drag4. A drag begins at the first event at which the finger is 10 points or more from where it came down, and the
  content then moves by the finger's way from the place of that event: nothing of the way up to it is made up. The logged
  offsets equal that difference at every move, both where the event stands at 10 points and where it stands at 16.33.
- D-drag5. Where the finger lifts moves nothing: every drag ended short of its lift by about half of one move of the finger
  (0.67 to 2.67 points), the lift carrying that part.
- D-drag1. A scroll view follows fingers and moves its origin with them [SV]. To tell scrolling from the use of a
  subview it waits briefly; a finger that moves far enough makes it cancel the subview's tracking and scroll [SV]. The
  page gives neither time nor distance.
- D-drag2. `touchesShouldCancel(in:)` tells whether a content view that was given the touch loses it: by default unless
  the view is a `UIControl`
  (https://developer.apple.com/documentation/uikit/uiscrollview/touchesshouldcancel(in:)).

The target delivers `touchesBegan` at once. By D-drag4 a drag begins at the first move 10 points or more from the start
along either axis (less a thousandth, for what adding up a way's steps loses), and then only is the finger taken for the
nearest scroll view from the hit view outwards whose content with its adjusted insets exceeds its bounds along the longer
axis of the way come. A finger that no scroll view takes then stays with the content, wherever it goes. The content view
of a taken finger `touchesCancelled` and its recognizers lose the touch, unless `touchesShouldCancel(in:)` keeps it. The
offset follows the finger from that place, stops at the ends of the content, and does not follow to the place of the lift
(D-drag5). The same holds for `nashi swipe`, a window's fingers and injected drags, which all send the same touches.
The 200-point steps in D-drag3 give different offsets at the single recorded speed. The offset rule uses the positions
of delivered events. How swipe speed affects those positions on the simulator remains open
([known gaps](../../known-gaps/UIKit/UIScrollView.md#how-far-a-drag-carries-the-content)).

Not probed, and settled by recordings of drags that log their touches: the delay of `touchesBegan`
(`delaysContentTouches`), the rubber band past the ends and the deceleration after the lift (offsets sampled during and
after; the model has neither), and which of nested scroll views takes a diagonal drag.

## The animated change on the target

The simulator animates in real time, and the target takes the animation as ended at once on the virtual clock (the goal of
the item). So the target holds the final offset when `setContentOffset(_:animated:)` returns, with true as with
false, and no virtual time passes. The states between are not reproduced. A probe of the final state must therefore let the
run loop turn until the offset has arrived, with a bound, and record only that end state. S10 records what is read
directly after the call; if the simulator's answer there is not the final offset, the target's differs by
this choice and the probe goes into the area's gaps file.

## Unspecified: confirm with a probe

Offsets and sizes are `.geometry` values, within one pixel (PROMPT.md §7.3), so the answers must lie further apart than that.
Unless a question says otherwise: frame (30, 40, 100, 80), content 300 by 400, in no window.

Creation

- S1. The defaults on a new view from `init()` and `init(frame:)`: every property named in "Scope", `bounds`, `clipsToBounds`
  with the layer's `masksToBounds`, `backgroundColor`, `isOpaque`, and the number of `subviews`. A scroll
  view may have indicator views from the start, only after a content size is set, or none until it scrolls.
- S2. The raw value of every case of `ContentInsetAdjustmentBehavior`, recorded whole, and `init(rawValue:)` for -1 and
  for one above the largest: nil, or a value that keeps the number. The same for the other three enumerations, and the raw
  values of the two deceleration rates as bits.

Offset and bounds

- S3. After `contentOffset` is set to (20, 35): `bounds.origin` of the view and of its layer, `bounds.size`, `frame` and
  `center`. The origin follows, or stays at 0.
- S4. The other way: `contentOffset` after `bounds.origin`, the whole `bounds`, or the layer's `bounds` is set.
  One store answers all three; separate stores give the old offset.
- S5. After an offset: the `frame` of a subview (unchanged, or moved by the offset) and its rectangle converted to the scroll
  view's superview (moved by the offset).
- S6. `contentOffset` outside the content: negative (-15, -25), beyond the end (500, 700), and with the content size
  still (0, 0). Kept, or limited to the content. The same through `setContentOffset(_:animated:)` with false, and with
  `bounces` false, where the limit may differ.
- S7. An offset that is not on a pixel, (10.1, 1.0/3.0), as bits: kept, rounded to a pixel, or through a `Float`.
- S8. Reducing `contentSize` while the offset lies beyond the new end; then growing the frame so that the content fits; and
  the same two with the view laid out between. The offset is kept, or moved back to the end, at once or at layout.
- S9. Changing `frame` and `bounds.size` with an offset of (20, 35): the offset is kept, or changed.

Animated change

- S10. `setContentOffset((0, 120), animated: true)` read directly after the call: the old offset or the new one. For a view
  in no window, and in a window that is shown.
- S11. The same after the run loop has driven it to its end, at most 2 seconds: the offset, the bounds origin and the
  subview's converted rectangle. Equal to the values of the call with false, or not.
- S12. An animated change to the offset the view already has; a second animated change before the first ends; and a call with
  false, or a plain assignment, before an animated one ends. The end state: the last call wins, or the first one's target
  comes back.
- S13. An animated change beyond the content, as in S6: the end state kept, or limited.

Insets

- S14. `contentInset` (10, 20, 30, 40) set on a view with offset (0, 0), and on one with offset (20, 35): whether the
  offset stays, or moves by the change of the top and left inset to (-20, -10). Then the inset set back to zero. Also
  before the content size is set.
- S15. `adjustedContentInset` for that inset in no window under each of the four behaviors: equal to `contentInset`. With a
  negative inset too.
- S16. In a shown window of the screen's size, with the scroll view over the whole window: `safeAreaInsets`, and
  `adjustedContentInset` minus `contentInset` under each behavior, for content smaller than the view, higher only, wider only, and
  both. `automatic` may equal `scrollableAxes`, `always`, or `never`. The view inside the safe area
  beside it, where `safeAreaInsets` is zero. Record the safe area of the host with each, since the sum depends on it.
- S17. `scrollableAxes` for small content with `alwaysBounceVertical` true, and with `alwaysBounceHorizontal` true; and
  content exactly as high as the view, as high as the view minus the safe area, and one point higher than the view. The
  comparison is with the height, or with the height without the insets.
- S18. When the offset follows an adjusted inset that comes from the safe area: a scroll view at offset (0, 0) that enters
  the shown window has the offset (0, 0) or (0, -top) after layout. The same when the behavior changes to `never` and back.
- S19. The log of `adjustedContentInsetDidChange()` in a subclass, with `adjustedContentInset` and `contentOffset` read inside,
  for: `contentInset` changed, set to the equal value, changed under `never`; the behavior changed with
  no safe area; and entering the window. Once per change or not at all, before or after the new value and offset are held.

Layout

- S20. Whether a change of `contentOffset` or of `bounds.origin` makes the scroll view lay out: the count of
  `layoutSubviews()` in a subclass after `layoutIfNeeded()`, for a new offset, the same offset again, a new
  `contentSize` and a new `contentInset`. UIKit apps rely on layout for each scroll, and no page read states it.
- S21. `contentSize` with a negative width, as bits with thirds, and with the frame left alone: kept, made 0, or rounded.

Edge insets

- S22. `UIEdgeInsets` through `JSONEncoder` and back: an array of four numbers in the order top, left, bottom, right, or a
  keyed form. Equality when one field differs, for each field, for 0 and -0, and for NaN.
  `String(reflecting:)` and `String(describing:)` of one value.

- S25. `CGRect.inset(by:)`, read as origin and size, on (10, 20, 100, 80), asked for:
  - four different positive fields, and four negative ones: the left and top field move the origin, and the sizes lose the
    sums of the opposite fields;
  - fields that add up to the width exactly, and to more than it, on one axis and on both: a size of zero, a negative size
    kept, or `CGRect.null`;
  - a rectangle of width 1 with left and right fields of 1e16 and -1e16, respectively: stored width bits distinguish
    sequential subtraction from subtraction of the sum of the fields;
  - a rectangle with negative width and height: standardized first, so that the result is inside the same area, or the
    fields applied to the stored origin and size. Use unequal fields, so that the two differ;
  - `CGRect.null`, `CGRect.infinite` and `CGRect.zero` with zero and with nonzero fields: returned as they are, or computed on;
  - one field NaN and one infinite, each in a probe of its own.
- S26. `NSCoder.string(for:)`: the exact text for (10, 20, 30, 40), to show the separator and whether whole numbers have a
  decimal point; for 0, -0 and -1.5; for 1.0/3.0, 0.1, 1234567.125, 1e-7 and 1e20, to show the number of digits and
  when an exponent appears; for NaN and both infinities.
- S27. `NSCoder.uiEdgeInsets(for:)`, recording the four fields:
  - the texts of S26 read back: the same bits, or rounded ones;
  - `{1,2,3,4}`, with a space after each comma, and with space around the braces and before the commas;
  - exponents, a leading `+`, `.5`, `nan` and `inf`;
  - not well formed: the empty text, no braces, three numbers, five numbers, a missing closing brace, text after it, a word
    in the place of the third number, `;` as separator, and the nested form of a rectangle. Each gives `zero`, or the
    fields read before the fault. Use nonzero numbers, so that the two differ.
  - empty individual fields, numeric prefixes followed by letters, leading text before the opening brace, and exponent
    overflow: distinguish rejection of the whole string from field-wise conversion and record the resulting field bits.

Opacity

- S28. `isOpaque` and the layer's `isOpaque`, read together on a detached scroll view: on a new one; after `isOpaque` is set
  to false and then to true; after `backgroundColor` is set to an opaque color, to one with alpha 0.5 and to nil, each
  with `isOpaque` left alone and after it was set to false. The answers to tell apart: the assignment is kept in both,
  in the view only, or ignored; and the background color changes neither, the layer's value only, or both. With a solid
  or translucent background already present, assign false and then true to the view. Also assign the layer's opacity
  directly, with and without a background, to distinguish independent opacity state from a shared store.

Structural snapshots

- S23. Each by `r.snapshot`: a scroll view with two subviews at offset (0, 0); the same at (20, 35); with
  an inset and the offset it leads to; content smaller than the view; a scroll view inside a scroll view, both with
  offsets; a subclass. They show which private children the simulator has and whether the root frames of the subviews
  carry the offset.

Each as a probe of its own, since the process may end. If it does, only that fact and the precondition are recorded (R66).

- S24. NaN and infinity in `contentOffset`, `contentSize` and `contentInset`, one property and one value for each probe.

Indicator length of content that fits

- S29 answered (`indicator_rest_window`, `indicator_rest_detached`). Content that fits gives the vertical indicator the
  content height plus the adjusted insets, less the track padding at both ends and less 6, at least 7, ending at the
  lower end of the track. In the full-screen window (padding 62 at both ends) heights 0, 100, 400 and 700 give 7, 66,
  366 and 666, and height 200 with content insets 100 and 300 gives 566. Detached, height 150 with insets 40 and 90
  gives 274.
- S30 answered (`indicator_rest_window`, `indicator_rest_resize`). The frame is taken when the offset changes. A later
  change of `contentSize` or of the bottom `contentInset` of content that fits leaves the 7-point frame, read at once and
  after layout.
- S31 answered in part. A `List` whose rows fit keeps the 7-point frame at first appearance and after its rows grow
  (`SwiftUI/List/indicator_rows_rest`, `indicator_rows_change`). A changed bottom safe area and a presented search give
  it the S29 length, with the lower padding the larger of the bottom inset and 62, or the keyboard's inset
  (`indicator_bottom_inset`; for the keyboard, the app's step `search` below). `indicator_sheet` keeps 7 points while a
  sheet covers the list and after dismissal. A presented search of three 50-point
  rows gives the list the indicator frame (396, 115, 3, 289), content size 402 by 295 and adjusted insets 62 and 405
  (`SwiftUI/List/searchable_indicator_presented_state`). A second scroll view is then under the hosting view (the same
  probe), of a private class in a superview of a private class (`searchable_second_scroll_class`), not hidden and with
  alpha 1 (`searchable_second_scroll_visibility`). The oracle's runs did not agree on its frame and bounds or its
  content size (`searchable_second_scroll_frame`, `_content`, quarantined).
- The recorded trees `apps/clean-architecture-swiftui/recorded-trees.json` show 229 in step `search` and 139 in `back`,
  and 543 2/3 in `flag` and `close`, after a sheet opened by a tap in the list, where `indicator_sheet` shows no change.
- A touch takes the new frame, not the sheet (`Tests/HiddenIndicatorApp/recorded-trees.json`). A pushed large-title list
  with fitting rows has a 24-point frame in step `push`, 234 1/3 in `touch`, after a tap on a row that does nothing, and
  the same in `open` and `close`, around a sheet opened from the toolbar. Its root list shows 7 in `launch`.

A list also takes a new frame when its content stops overflowing: step `search` of the app shows the length of the
filtered content after the unfiltered list overflowed. With a large title and no search the list's track is padded by
the top inset less the title's 52 points (step `flag` of the app).

Not modeled: the 24 points of the recording app's step `push`; the model keeps 7 until a touch. No probe or goal step
reads it.

Not probed, and settled by the inputs named: a touch on a list whose content overflows, or on a plain scroll view whose
content fits (a recorded tap in each), where the model takes no new frame; whether the frame is taken when the touch
begins or ends (a recording that holds the touch down), where the model takes it at the start; the horizontal indicator of fitting content with track padding (a detached
or windowed view with fitting width and horizontal safe-area padding), where the model applies the vertical rule; and a
plain scroll view whose content starts or stops overflowing without an offset change (the S30 steps with heights above
and below the viewport), where the model takes a new frame at layout.

## Notes for the probes

- Probes set the content size, offset and insets explicitly and read the model values, never `presentation()`. Nothing of the
  time an animation takes is recorded.
- S10 to S13, S16 and S18 need a shown window. Use `UIWindow(frame:)` with an explicit frame and hide it at the end.
- `alwaysBounceVertical`, `alwaysBounceHorizontal` and `bounces` trap on the target until their behavior is implemented;
  S6 and S17 keep them in probes of their own.
- The delegate is not implemented, so no probe of this area observes its calls.
- The compile probes are named in `compileProbe`. Those of members whose types the target lacks fail there; the gaps
  file lists them.

## Probe coverage

Public probes exercise S1–S28, including the entire listed enum case domains, standalone nonfinite inputs,
layout and inset callbacks, window and detached adjustment, and structural snapshots. Compile probes
cover the entries with a `compileProbe` in this area, including the four overrides, `==(_:_:)` and the three functions of D22 and D23.
For S25, the probes record stored rectangle components as bits and their null, infinite and empty classifications.
For S26–S27, the probes record exact strings and parsed fields as bits, including malformed text and formatted-value round trips.
The holdout samples size and offset storage,
bounds and coordinate conversion, out-of-range and fractional values, inset effects, immediate
programmatic movement, hierarchy snapshots, rectangle insetting, numeric formatting, text parsing and opacity after background changes with alternate inputs.
Public goldens have been collected for S1–S28.
Animated end-state probes bound run-loop driving to less than one second as required by R19.

S28: `opaque_default` records true for both the view and layer.
`opaque_assignment` records false for both after assigning false, then true for both after assigning true.
`opaque_background_default` records (true, false) for both a solid and a translucent background,
and (true, true) after clearing the background. `opaque_background_false` records (false, false)
at all three background assignments. The four override compile probes also have oracle goldens.

`opaque_assignment_with_background` records (true, false), (false, false), and (true, false)
for the initial value and the false and true view assignments, with either a solid or a translucent
background. `opaque_layer_assignment` records (true, false) after setting the layer to false,
then (false, true) after setting the view to false and the layer to true.
`opaque_layer_assignment_with_background` records (true, true) and (true, false) after assigning
true and false directly to the layer with a translucent background.
The model stores the view hint independently. Assigning the view hint or background updates the
layer's hint to true only when the view is opaque and the background is nil. A direct layer
assignment changes only the layer's own hint.

## Ended the process

The oracle result `001797724439783-8e705982` reports an uncaught geometry exception for both
assignments to `UIScrollView.contentOffset` with x equal to `CGFloat.infinity` or `CGFloat.nan`
and y equal to 10. In both cases the detached receiver had frame (30, 40, 100, 80),
content size (300, 400), zero initial offset, and zero insets. The offset setter requires finite
coordinates for valid bounds geometry. Both crashed probes were discarded. Public probes record
the state just before the setter and the offset and bounds for finite coordinates with the same
other inputs, including a large finite coordinate. The nonfinite content size and inset probes
remain separate.


## Oracle answers

- S1: `defaults_init` and `defaults_frame` show zero size, offset and insets, automatic adjustment, clipping and layer masking on, absent background, opaque, and no children.
- S2: The five raw-value probes record sequential values starting at zero in their listed case order, and preserve unknown integer raw values. The rates are 0.998 and 0.99.
- S3–S5: `offset_bounds`, `bounds_origin`, `bounds_whole`, `layer_bounds` and `offset_conversion` establish the shared bounds origin and unchanged child frame.
- S6–S9: The offset property and method probes retain out-of-range offsets, even with bouncing disabled. `offset_precision` records 10.1 as 10 and 1/3 unchanged, consistent with alignment to the pinned screen scale. `size_shrink` and `size_shrink_layout` clamp to the smaller content extent and then zero on frame growth. `frame_resize` and `bounds_resize` preserve an in-range offset.
- S10–S13: `animated_immediate_detached` records the final offset immediately. `animated_immediate_window` records the initial offset. The end-state probes record the requested offset, including beyond the content. `animated_interrupt_method` and `animated_replace` hold the later request. `animated_interrupt_property` records (40, 202) after an assignment of (40, 60) while the earlier animation is in flight. The target completes the earlier change before the assignment, and therefore holds (40, 60).
- S14–S15: `inset_offset_empty` moves an empty view to the negative leading insets. `inset_offset_zero` and `inset_offset_nonzero` preserve the offset with content present. Both detached adjustment probes return the assigned insets.
- S16–S17: The window adjustment probes record top 62 and bottom 34 for the full pinned screen, and zero inside the safe area. Automatic and scrollable axes add vertical safe area when content height exceeds bounds height, including by one point, or vertical bouncing is forced. Always adds the entire safe area.
- S18–S19: `adjusted_entry_offset` moves to negative top on entry and zero on switching to never, then stays zero on switching back. `adjusted_callback_entry` records the adjusted inset and moved offset inside the callback. `adjusted_callback` records one callback per changed inset and none on identical values or behavior-only changes without safe area.
- S20: `layout_changes` records layout for changed offset or bounds origin, but none for identical offset, size or inset changes in that setup.
- S21–S22: `size_precision` and `size_storage` preserve size values. `edge_insets_coding` confirms the unkeyed representation. `edge_insets_equality` records field equality and `edge_insets_description` the imported struct spelling.
- S23: The snapshots show unmodified child frames. The offset snapshots include two transparent indicator subtrees, absent in the zero, inset and small-content snapshots without offset changes. The additional results are below.
- S24: `size_nan`, `size_infinity`, `inset_nan` and `inset_infinity` retain the assigned nonfinite values. Nonfinite offsets terminate the process as described above.

## Edge inset function oracle answers

- S25: `edge_rect_positive`, `edge_rect_negative` and `edge_rect_negative_dimensions` move the stored origin by left and top and subtract the opposite fields from the stored sizes. `edge_rect_exact_width`, `edge_rect_excess_width` and `edge_rect_excess_both` retain zero and negative sizes. `edge_rect_null_positive` computes negative sizes even for the null rectangle, and `edge_rect_infinite_positive` retains the infinite rectangle's components. `edge_rect_nan` and `edge_rect_infinity` propagate the nonfinite field through the corresponding origin and size.
- S26: `edge_string_whole_signed`, `edge_string_precision` and `edge_string_nonfinite` record braces, comma-space separators and numbers consistent with 17 significant digits in general decimal format, including signed zero, lowercase exponent and lowercase nonfinite spellings.
- S27: `edge_parse_spacing` accepts spaces around braces and numbers. `edge_parse_number_forms` accepts signed decimal fractions and exponents, and replaces nonfinite spellings with zero. `edge_parse_bad_field` replaces an unrecognized field with zero while preserving the other fields. `edge_parse_bad_arity` requires at least four fields and ignores a fifth. `edge_parse_bad_delimiters` requires opening and closing braces and comma separators, rejects the nested rectangle form shown, and ignores trailing text after the closing brace. These acceptances go beyond D23's documented well-formed input. The three `edge_string_roundtrip_*` probes preserve finite bits, including negative zero, and replace nonfinite spellings with zero.

- S25: `edge_rect_rounding_order` records width 1 for width 1, left inset 1e16 and right inset -1e16. The opposite fields are summed before subtraction from the stored size.
- S27: `edge_parse_empty_field` records zero for all four fields on `{1,,3,4}`. `edge_parse_partial_number` records (1, 2, 3, 4) for `{1x,2,3,4}`, accepting a numeric prefix. `edge_parse_leading_text` records (1, 2, 3, 4) for `prefix {1,2,3,4}`, accepting text before the opening brace. `edge_parse_overflow` records positive infinity for the first field of `{1e999,2,3,4}` and retains the other three fields. These match the existing NSString numeric conversion once the first four fields have been found.

## Follow-up oracle answers

- S7: `offset_half_pixel_property` and `offset_half_pixel_method` record nearest-pixel alignment with ties toward positive infinity and a positive zero for negative offsets near zero. The negative one-third and two-thirds outputs differ by one ULP from the corresponding negated positive outputs. Aligning the fractional part above the integral floor and adding that floor reproduces these bits. `offset_half_pixel_bounds` preserves the input bits directly.
- S22: `edge_insets_description` records both `UIEdgeInsets(top: 10.0, left: 20.0, bottom: 30.0, right: 40.0)` and its reflective spelling prefixed by `__C.`. The target uses a C struct in a separate Clang module, staged with the foundational headers and exposed through UIKit. This matches the value type's imported identity as well as its fields.
- S23: `snapshot_indicator_before_start`, `snapshot_indicator_beyond_end` and `snapshot_indicator_small_with_offset` show that layout clamps the bounds origin after a programmatic offset outside the content; the offset property probes read the unclamped value before layout. The two single-axis snapshots still have both transparent indicator views. Their cross-axis thickness is 3 and their trailing edge lies 3 points from the viewport edge. The interior colored view has alpha 0.35 and corner radius 1.5.
- The indicator geometry in `snapshot_indicator_wide_viewport`, `snapshot_indicator_tall_viewport` and `snapshot_indicator_inset_only_overflow` is consistent with a track of viewport minus 6 vertically or minus 9 horizontally, with a thumb length proportional to the viewport divided by total content extent including insets, at least 36 for overflow. The asymmetric inset, near-end, at-end, nested and large-ratio snapshots constrain position along that track and the trailing clearance. The model uses a leading distance of 3, progress along the scrollable extent, and an upper position limit of track minus thumb length minus two screen pixels.
- `snapshot_indicator_small_with_offset` records thumb lengths of content extent minus 6 and trailing alignment when the content fits but an offset beyond its end was requested.
- The geometry records now use scalar arrays. This retains their recorded fields and geometry comparison while permitting the recorder to accept the target's values.

## Content growth and window visibility

- S8: `size_grow_negative` records (-20, -30) before increasing content from (300, 400)
  to (400, 500), and (0, 0) immediately afterward and after layout. `size_grow_beyond`
  records (500, 700) before growth and (300, 420) afterward and after layout. Growth
  clamps the offset immediately to the new extent, as shrinking does.
- S18: `adjusted_visibility_nonzero_offset` records zero insets and (20, 35) while
  detached. Immediately on attaching to an already shown full-screen window, the
  adjusted insets are (62, 0, 34, 0) and the offset is (20, -27). Layout, hiding the
  window, layout while hidden, showing it again and subsequent layout all retain these
  values. On first entry to a shown window, the offset moves by the difference of
  the leading adjusted insets even when it starts away from the leading edge.
  Previously established safe-area contributions persist through the window's hide/show
  transition, contrary to a reading of D15 in which a hidden ancestor resets those insets.

## Boundary transition oracle answers

- S9: The eight `frame_resize_*` and `bounds_resize_*` probes ending in
  `negative` or `beyond` record immediate clamping when either viewport size
  changes. The negative offset becomes (0, 0). For the beyond-end offset,
  enlargement to (160, 130) gives (140, 270), and reduction to (60, 50) gives
  (240, 350). Layout leaves those offsets unchanged.
- S14: `inset_offset_fitting`, `inset_offset_zero_width` and
  `inset_offset_zero_height` show that a content inset change clamps each axis
  independently. When the total extent including the new insets fits, the
  offset is the negative leading inset on that axis. Overflowing axes retain
  in-range offsets. `inset_offset_empty_nonleading` moves both axes to the
  leading inset even from a nonleading offset. `inset_offset_reduce_leading`
  clamps from (-20, -10) to (-8, -4) when the leading insets shrink, then to
  (0, 0) when they are removed. Layout does not change these values.
- S18: `adjusted_behavior_nonleading` records safe-area insets (62, 0, 34, 0)
  throughout. Changing automatic adjustment to never clamps the offset from
  (20, 35) to (20, 26) immediately. Switching back retains (20, 26).
  `adjusted_detach_reattach`, `adjusted_hide_scroll` and
  `adjusted_hide_parent` record the same safe-area insets, adjusted insets
  and offset (20, 35) after each transition and after layout. These observed
  retention rules contradict D15's general statement about a view without
  a visible hierarchy for the scroll views tested. The subsequent plain-view
  probes establish the same retention behavior. The model establishes the
  cached inset on attachment, the view's own geometry changes and layout.
  Removal retains the last established value even if ancestor geometry
  has changed without layout, as shown by the later pending-hierarchy
  probes. Reading the getter does not change the cached value.
- S23: `snapshot_indicator_second_layout` shows identical leading/trailing
  geometry after the second layout. For fitting content the model uses
  trailing alignment and a minimum thumb length of 7 points, which is
  observed in `snapshot_indicator_nonpositive_extent` for zero and negative
  total extents. The minimum-length thumb ends within its track, which
  reserves an additional 3 points at the horizontal trailing edge. `snapshot_indicator_tiny_viewport` retains the 36-point
  minimum overflowing thumb even when wider or taller than the viewport.
  `snapshot_indicator_late_subview` shows ordinary insertion order: a child
  added after the indicators stays above them.

## Late safe-area and indicator oracle answers

- S18: `adjusted_size_after_entry_leading` shows that a tall content size set
  after entry changes the adjusted insets to (62, 0, 34, 0) and the offset
  to (0, -62) immediately. `adjusted_size_after_entry_nonleading` gives
  (0, -27) from (20, 35): the leading inset delta moves the vertical offset
  and the size change clamps the fitting horizontal axis. Reducing the
  content size again gives (0, 0), as in `adjusted_size_after_entry_reduce`.
  `adjusted_vertical_bounce_after_entry` and `adjusted_always_after_entry`
  also move to (0, -62); horizontal bounce alone leaves zero insets and
  offset. `adjusted_frame_safe_area_transition` records (0, -62) on moving
  from inside the safe area to filling the window and (0, 0) on returning.
  The automatic safe-area contribution changes move the offset by the
  leading inset delta, before clamping for a changed size.
- D15: The `safe_area_view_*` and `safe_area_scroll_*` frame probes agree
  for the two receiver types. The top and bottom excluded regions are
  limited to the pinned screen's 62 and 34 points, even when the frame
  extends outside the window. The short views inside the excluded regions
  record 52 or 24 points, greater than their own height, so the inset is
  limited by the screen's excluded region and not by the view's size.
  `safe_area_view_removed_prior_read` and
  `safe_area_view_removed_no_prior_read` retain (62, 0, 34, 0) after
  removal and layout. Both hiding probes do the same. These observations
  contradict D15 for both receiver types. `safe_area_view_parent_moved`
  records a child's top inset of 62, then 22, then zero, then 62 after
  successive layouts. The values immediately before those layouts retain
  the previous established inset. A read does not establish or refresh it.
- S23: `snapshot_indicator_inset_moves_empty` and
  `snapshot_indicator_window_entry` show both indicators after automatic
  offset changes. `snapshot_indicator_bounds_origin` and
  `snapshot_indicator_equal_offset` show no indicators after assigning
  the bounds origin directly or assigning an unchanged offset.
- The shown-window snapshot records a leading track position 65 on both
  axes relative to its bounds origin, and lengths 653 vertically and
  182 1/3 horizontally. The additional observations below distinguish
  separate top and bottom track padding.

## Indicator track-padding oracle answers

- S23: `snapshot_indicator_safe_area_top_only` records safe and adjusted
  top insets of 32, bottom insets of zero, and vertical and horizontal
  thumb lengths of 124 1/3 and 213. The vertical track starts at 35
  (the safe top plus 3); the horizontal track retains its detached
  leading margin of 3. Its effective vertical and horizontal track lengths
  are consistent with 322 and 353 points respectively.
- `snapshot_indicator_safe_area_bottom_only` records zero top inset and
  a bottom inset of 14, with thumb lengths of 123 and 164. The vertical
  track retains its leading margin of 3 and ends 45 points from the
  viewport's bottom; the horizontal track has 45-point margins on both
  ends. This is consistent with additional lower track padding of 42.
- The matched full-screen snapshots record safe-area insets of (62, 0, 34, 0)
  in both adjustment modes. `snapshot_indicator_safe_area_full_automatic`
  records the adjusted contribution of (62, 0, 34, 0), offset (20, 35)
  and thumb lengths 653 and 182 1/3. `snapshot_indicator_safe_area_full_never`
  records zero adjusted insets, offset (20, 26) after layout, and lengths
  722 2/3 and 182 1/3. The track padding is unchanged across the two
  modes, while the vertical proportional thumb length reflects the
  changed adjusted content extent.
- The model uses the safe top for the vertical leading padding and
  the lower indicator exclusion for the vertical trailing padding and
  both horizontal ends. The two bottom-overlapping snapshots record
  effective lower padding 28 points greater than the positive bottom
  safe inset. The horizontal track reserves extra corner clearance
  only when its padding is less than the indicator thickness. Track
  padding uses screen geometry, while the existing proportional thumb
  calculation uses adjusted content insets.

## Lower indicator clearance oracle answer

- S23: `snapshot_indicator_safe_area_bottom_clearance` records zero safe
  and adjusted insets, with offset (20, 35), for a viewport ending 40 points
  above the screen bottom. The vertical indicator length is 132 2/3 and
  its frame origin is (376, 51); the horizontal length is 188 1/3 and its
  frame origin is (55 1/3, 389). With the existing proportional thumb
  calculation, these values give effective lower track padding of 22
  points. Together with the previous full-screen and bottom-only
  snapshots, this establishes a 62-point lower indicator exclusion
  on the pinned screen, independent of whether the bottom safe inset
  is positive. The model limits the viewport's overlap with that
  excluded region to 62 points. It establishes and retains this
  padding at the same geometry and attachment transitions as the
  view's safe-area insets.

## Safe-area callback transition oracle answers

- S18–S19: `adjusted_callback_parent_moved` records the original top
  inset 62 and offset (0, -62) immediately after the parent's move.
  Layout changes the inset to zero, the offset to (0, 0), and calls
  `adjustedContentInsetDidChange()` once. Returning the parent produces
  the reverse change on layout, also with one callback.
- `adjusted_callback_center_changed` and `adjusted_callback_reparented`
  record the same inset and offset changes immediately when the scroll
  view's own center changes or it moves between parents in the same
  window. Later layout adds no callback. In each case the callback reads
  the new safe area, new adjusted inset and final translated offset.
- `adjusted_callback_first_show` records the full-screen safe and adjusted
  insets (62, 0, 34, 0) and offset (0, -62) after laying out the scroll
  view in its still-hidden window. Showing that window and laying out
  afterward produce no further callback. Safe-area geometry is therefore
  established on window layout as well as when the window first shows.
- `adjusted_callback_always_to_automatic` and
  `adjusted_callback_bounce_disabled` record the removal of the vertical
  adjusted inset for fitting content immediately, with offset (0, 0) and
  one callback that reads the new values. Subsequent layout adds no callback.
- The model reports established screen-inset changes through one geometry
  transition shared by the view's setters, hierarchy refreshes and layout.
  It stores the safe area and indicator geometry first, applies the leading
  inset delta and any viewport-size clamp, records the adjusted state and
  calls the adjusted-inset callback only for changed adjusted values.
  This also applies when the view has no pending layout of its own.
  The documented callback rule D16 applies to geometry changes, while
  the oracle probes above establish their timing for center, parent movement,
  reparenting and first show.

## Nested safe-area and pending hierarchy oracle answers

- S18–S19 and D15: `safe_area_nested_plain_automatic` and
  `safe_area_nested_scroll_automatic` record zero inner safe insets at
  entry, after layout, at zero outer offset, at (0, 100), and at the
  outer end (0, 634). The inner scroll also retains zero adjusted insets
  and offset, with no callbacks.
- `safe_area_nested_plain_never` and `safe_area_nested_scroll_never`
  initially record zero inner safe insets on attaching the outer view.
  Layout establishes a top inset of 62, retained at every later outer
  offset including the end (0, 600). The inner scroll records adjusted
  top 62, offset (0, -62), and one callback at the first layout, with
  no callbacks on subsequent outer scrolling.
- These observations establish that the outer scroll view's adjustment
  consumes the safe-area contribution for its content descendants, that
  unconsumed insets apply in content coordinates independent of the
  outer bounds origin, and that nested insets are established on layout
  rather than on entry. The model applies the remaining exclusion
  regions to the descendant's content-space rectangle and uses the
  content extent, at least the available viewport, for its region.
- All `safe_area_pending_*` probes retain the previous established inset
  immediately after the parent's move without layout. Removal retains
  that value even after detached layout. Transfer to the second shown
  window whose geometry matches the original position also retains the
  inset, with no intermediate callback in either direction. The scroll
  variants retain their original adjusted inset and offset and have
  empty callback logs. This supersedes the earlier assumption that
  detachment should recompute the pending geometry. The model captures
  no new geometry in the old hierarchy before removal or transfer;
  attachment establishes the new hierarchy's viewport insets.

## Nested content boundary and explicit inset oracle answers

- D15: `safe_area_nested_plain_bottom_never` places a 180-point child at
  y = 1294 in a full-screen outer scroll view of content height 1474.
  With adjustment disabled, the child's safe-area insets are (0, 0, 34, 0)
  at outer offset zero, immediately after scrolling to (0, 600), and
  after layout. The lower excluded region is measured from the end of
  the content extent and remains independent of the outer bounds origin.
- S18: `safe_area_nested_explicit_insets` records inner safe and adjusted
  insets of (62, 0, 0, 0) under never adjustment, both before and after
  assigning outer content insets of top 10 and bottom 20. The outer
  adjusted insets change from zero to (10, 0, 20, 0). Switching the outer
  adjustment to automatic produces outer adjusted insets (72, 0, 54, 0)
  and zero inner safe and adjusted insets. Explicit content insets do
  not consume the safe-area contribution for descendants. Only the
  automatic safe-area portion of the outer adjusted inset is consumed.
  The implementation calculates this portion separately and uses the
  same calculation for the outer adjusted inset and its descendants.

## Fitting nested content, frame changes and indicators

- D15 and S18–S19: The eight `safe_area_nested_growth_*` probes record
  children of an outer scroll view whose content is unset or fits the
  viewport. With zero explicit insets the top, bottom, and near-bottom
  children have safe-area insets of 62, 34, and 4 respectively on the
  corresponding edges. With explicit top 10 and bottom 20 insets they
  have 52, 34, and 14. The model uses a viewport-sized region beginning
  at the negative leading adjusted inset when content fits. When the
  content grows under never adjustment, the established child insets
  remain unchanged even after layout. Under automatic adjustment the
  growing content consumes the safe-area contribution, and layout
  updates the child insets to zero, translating the nested scroll
  offset to zero and delivering one adjusted-inset callback.
- `safe_area_nested_child_frame_automatic` and
  `safe_area_nested_child_frame_never` show immediate child geometry
  refresh. Under never adjustment the top inset changes from 62 to zero
  in the interior, the bottom becomes 34 at the content end, and the
  top returns to 62 at the origin. Under automatic adjustment the
  child insets remain zero.
- S23: `snapshot_nested_indicator_automatic_start` and
  `snapshot_nested_indicator_never_start` show the inner indicator's
  top exclusion of 62 in both adjustment modes, independent of the
  consumed safe-area contribution. The never-start snapshot also
  has outer indicators despite an unchanged zero offset. The two
  `snapshot_nested_indicator_*_end` snapshots show no inner lower
  indicator clearance and the horizontal thumb length is 263 1/3.
  The structural model propagates the top indicator exclusion through
  content coordinates and establishes indicators during layout of an
  overflowing viewport with indicator clearance. The two end snapshots
  also show the outer vertical thumb reaching its padded track end.

## Requested offset and indicator relayout oracle answers

- S23: `snapshot_indicator_never_relayout_exact_end` and
  `snapshot_indicator_never_relayout_beyond_end` establish the same
  offset (20, 26) and vertical indicator root frame
  (396, 82 2/3, 3, 722 2/3) on both layouts. Both leave 3 2/3 points
  of clearance before the padded track end. The original requested
  offset does not determine this clearance. The nested end snapshots
  have a fitting horizontal extent and their outer vertical thumb
  reaches its padded track end. The model retains the additional
  clearance when the perpendicular content axis overflows or the
  trailing safe-area padding does not cover the indicator thickness.

## Perpendicular-axis indicator clearance oracle answers

- S23: `snapshot_indicator_never_vertical_only_end` and
  `snapshot_indicator_never_both_axes_end` use the same full-screen
  viewport, never adjustment, content height 900 and offset (0, 26).
  With content width 402 the vertical indicator root frame is
  (396, 86 1/3, 3, 722 2/3), reaching the padded track end. With
  width 600 the frame is (396, 82 2/3, 3, 722 2/3), leaving the
  additional 3 2/3 points of clearance. The horizontal indicator
  root frames are (65, 868, 272, 3) and (65, 868, 182 1/3, 3),
  respectively. These matched observations establish perpendicular-axis
  overflow as the distinguishing condition for the vertical trailing
  clearance, consistent with the existing implementation.
