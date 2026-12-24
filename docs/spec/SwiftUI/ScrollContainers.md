<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ScrollContainers

Spec memo for `ScrollView`, `LazyVStack` and `LazyHStack` with pinned section views, and `ScrollViewReader` with
`ScrollViewProxy.scrollTo(_:anchor:)`. Evaluation and identity are in [ViewCore](ViewCore.md), size and place in
[Layout](Layout.md), the `UIScrollView` model in [UIScrollView](../UIKit/UIScrollView.md), `List` in [List](List.md). What is
left out is in [the gaps file](../../known-gaps/SwiftUI/ScrollContainers.md).

No oracle probe of this area has run. Everything under "Documented behavior" comes from the cited pages alone.

## Sources

Fetched 2026-12-24, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [views] | S/scroll-views |
| [SV] [SV.init] | S/scrollview, S/scrollview/init(_:content:) with init(_:showsindicators:content:) |
| [SV.members] | S/scrollview/content, /axes, /showsindicators, /body |
| [V] [V.init] | S/lazyvstack, S/lazyvstack/init(alignment:spacing:pinnedviews:content:) |
| [H] [H.init] | S/lazyhstack, S/lazyhstack/init(alignment:spacing:pinnedviews:content:) |
| [perf] | S/creating-performant-scrollable-stacks |
| [group] | S/grouping-data-with-lazy-stack-views |
| [pinned] | S/pinnedscrollableviews, /sectionheaders, /sectionfooters |
| [reader] | S/scrollviewreader, /init(content:), /content |
| [proxy] [scrollTo] | S/scrollviewproxy, S/scrollviewproxy/scrollto(_:anchor:) |
| [indicators] [visibility] | S/view/scrollindicators(_:axes:), S/scrollindicatorvisibility with its four values |
| [axis] | S/axis, S/axis/set, their members |
| [section] | S/section, S/section/init(content:footer:), init(content:header:footer:) |
| [optionset] | https://developer.apple.com/documentation/swift/optionset |

## Scope

Must match: the global frames of the scroll view, of its content and of the children of a stack; the content size and offset;
which children of a lazy stack are built, appear and disappear while scrolling; the place of pinned headers and footers; where
`scrollTo` lands; the effect of a drag through a session; the indicators; the safe area. `List` is a scroll view too [views],
so `scrollTo` reaches its rows.

At most 70 public probes. Single pixels are bounded by PROMPT.md §7.6, "Single pixels in a line of an app": indicator
edges and whatever shows through a translucent header are not owed to the pixel. That the content, the headers, the
footers, their texts and a visible indicator are drawn is held by a unit test on the picture of a session.

## Declarations

- `Sources/SwiftUI/ScrollContainers.swift` declares every member of the area; all of them trap. The footer initializers of
  `Section` are declared there too: a footer can only be pinned where a section has one. `Section` has no stored footer yet.
  A `List` that is given a section with a footer is not part of this area and must trap with its name until
  `SwiftUI/ListStyling`, never drop the footer silently.
- `Axis` is declared here, being the type of `ScrollView.axes`. The raw types of `Axis`, `Axis.Set` (taken as `Int8`, as
  `Edge` has it) and `PinnedScrollableViews` (taken as `UInt32`) are on no page; a compile witness settles each.
- The pages show the builders as `ContentBuilder`; Nashi writes `ViewBuilder`, as elsewhere.

## Documented behavior

Scroll view

- D1. A scroll view shows its content in a scrollable region and follows the platform's scroll gestures. It scrolls
  horizontally, vertically or both, and does not zoom [SV]. The default axis is vertical [SV.init] [SV.members].
- D2. `showsIndicators` is true by default; with false there is no indicator [SV.init] [SV.members]. Indicators show for a
  while and are not permanent [SV]. The initializer with `showsIndicators` is deprecated in 27.3 [SV.init].
- D3. Where the content starts can be changed with `defaultScrollAnchor` [SV], which belongs to `SwiftUI/ScrollPosition`.
- D4. A frame limit on the scroll view makes content wider than it scroll inside it [perf].

Indicator visibility

- D5. `scrollIndicators(_:axes:)` sets the preference for the scrollable views below it, on both axes by default. A scroll
  view does not hand the setting of the axes it scrolls on to scroll views nested inside; they inherit only the other
  axes [indicators].
- D6. `hidden` asks for no indicators, `visible` for indicators, which may still show only while scrolling on iOS, and
  `automatic` leaves it to the view [indicators] [visibility]. `never` acts as `hidden` and also overrides a view that
  would keep them [visibility]. The pages do not say which wins between this modifier and `showsIndicators`.

Lazy stacks

- D7. A lazy stack creates its items only when it needs them on screen [V] [H], "visible or almost visible" [views]; a plain
  stack builds all of them [views] [perf]. Geometry is known only for what has become visible, which trades some layout
  accuracy for speed [perf]. Lazy stacks do not scroll by themselves [group].
- D8. `LazyVStack` takes a horizontal alignment and `LazyHStack` a vertical one, `.center` by default; `spacing` nil lets
  the stack choose a default distance for each pair of neighbours; `pinnedViews` is empty by default [V.init] [H.init].
- D9. `Section` groups the children of a lazy stack; it draws nothing itself and may hold a header and a footer [group].
  By default these scroll with the content. With `sectionHeaders` headers stick to the top, with `sectionFooters` footers to
  the bottom; in a horizontal stack to the leading and the trailing edge [group] [pinned].

Reader and proxy

- D10. `ScrollViewReader` gives its builder a proxy. The proxy may be used only from actions made there, such as a button
  or `onChange`; using it while the builder runs is a runtime error [reader] [proxy].
- D11. `scrollTo(_:anchor:)` looks through the scroll views the reader contains for the first with a child of that
  identifier and scrolls to it [scrollTo]. Identifiers come from `id(_:)` or from `ForEach` [reader].
- D12. With no anchor it scrolls the least amount that makes the view wholly visible. With an anchor, the point of that
  unit position in the view is brought to the point of the same unit position in the scroll view [scrollTo].
- D13. The reader's example calls it inside `withAnimation` [reader]. Animation is `SwiftUI/Animations`; here the probes
  record the offset at rest only.

Option sets

- D14. `Axis.Set` and `PinnedScrollableViews` are option sets: each member is a bit and sets combine as sets
  [axis] [pinned] [optionset]. The numbers of the bits are on no page.

## Dragging

A probe cannot touch (PROMPT.md §2.3a). A finger in a session scrolls by the model of
[UIScrollView](../UIKit/UIScrollView.md), "Dragging": the 10 point distance, the stop at the ends and the absence of
deceleration and rubber band are Nashi's choices and no recording holds them. A `ScrollView` must move by the same model,
along its own axes only; a drag across its axis leaves it where it is and may move an enclosing scroll view. A drag that
starts on a button in the content scrolls and does not run the button's action.

## Drawn parts and landscape

A scroll view draws no background of its own; what is behind it shows. In a session turned to either landscape the
background of the screen that holds a scroll view reaches the edges of the screen on every side, under the side insets too,
while the content keeps its frames: the rule of [List](List.md), "The background in landscape", decided in one place
(`backgroundReach` in `Sources/SwiftUI/SystemParts.swift`). It holds for a screen alone, in a `NavigationStack`, pushed, in a
tab and in a sheet, whose background ends at the sheet's edges. A pinned header over a safe area edge follows S10.

## Probing

- Frames are read with `GeometryReader` in global coordinates; offsets and sizes are within one pixel (PROMPT.md §7.3).
- The container is reached with public API only, by walking `subviews` from the hosting view and testing `as? UIScrollView`
  (as in [List](List.md)). Record how many there are and `frame`, `contentSize`, `contentOffset`, `contentInset`,
  `adjustedContentInset` and `showsVerticalScrollIndicator` / `showsHorizontalScrollIndicator`.
- Programmatic scrolling is by `scrollTo` from an `onChange`, or by `setContentOffset(_:animated: false)` on that view.
- Which children exist is told by counts of `body`, `init` of the row view, `onAppear` and `onDisappear`, each recorded
  with the offset at which it happened.
- Use children of fixed size large enough that the alternatives below differ by more than a pixel.

## Unspecified: confirm with a probe

Unless a question says otherwise: the full portrait screen, a vertical `ScrollView`, rows 44 high.

Scroll view layout

- S1. Size on each axis: all of the proposal, or the content's size across the scroll axis. Content narrower than the screen:
  the scroll view as wide as the screen or as the content; the content centered or at the leading edge. The same for a short
  content along the axis (at the top or centered) and for a horizontal scroll view (its height, and the content's vertical
  place).
- S2. What the content is proposed: nil along the scroll axis and the width across, or other values. A `Color`, a `Spacer`, a
  shape, a `GeometryReader` and a wrapping `Text` as content tell the candidates apart (10 points, 0, the viewport, the
  ideal size). `fixedSize` and `frame(maxHeight: .infinity)` content likewise.
- S3. Several children given to the builder without a stack: stacked vertically (horizontally for a horizontal view) with
  default spacing, with zero spacing, or overlaid.
- S4. `ScrollView([.horizontal, .vertical])` with content smaller and larger than the screen: proposal, content size, where
  the content sits, initial offset. An empty axis set: scrolls vertically or not at all.
- S5. An empty content: the content size and the scroll view's size.

Safe area

- S6. Whether the container is a `UIScrollView` by `as?` and how many; its frame: the whole screen with adjusted insets 62
  and 34, or the region inside the safe area with zero insets. The first child's global y at rest (62 either way) and where a
  child scrolled upward past y = 62 still is in the picture.
- S7. A scroll view that does not touch a safe area edge (inside padding), and one in a `NavigationStack` with a large title:
  insets, offset at rest, and whether the title collapses on scrolling.
- S8. `GeometryReader` as content: the size and `safeAreaInsets` it reads. A `Color` behind the scroll view with
  `ignoresSafeArea` shows through.

Lazy stacks

- S9. Default spacing and alignment of rows, `Text` and `Color` rows, against `VStack` of the same children; the stack's width
  (the proposal or the widest child) for narrow rows; the same for the height of `LazyHStack`. A lazy stack outside any
  scroll view: all children built or those that fit.
- S10. A pinned header: its global y once its section has scrolled past the top (the safe area top, or the screen's edge at
  0), how the next header pushes it out, whether it is above the rows in z order, and whether a footer pins at the bottom
  safe area edge already before its section's end is on screen. The same for `LazyHStack` at the leading and trailing
  edges, and with both kinds pinned. Headers with nothing pinned scroll away. A non-`Section` child is never pinned.
  `Section` in a `VStack` or a plain `ScrollView`: header, content and footer in a row and no pinning.
- S11. Which rows are built and appear at first: only the rows that intersect the screen, those plus a fixed count, or plus a
  distance; whether rows under the safe area count. 100 rows of 44 and of 200 points tell a count from a distance.
- S12. On scrolling down and back: which rows appear and disappear and at what distance from the edge, whether an already
  built row's `body` runs again, and whether its `@State` survives leaving the screen.
- S13. Content size while rows are unbuilt, with rows of varying height (first rows short, later ones tall): the sum of all, an
  estimate from the built ones (which mean), or a fixed number; the values after several steps of scrolling.
- S14. A lazy stack that is not the only child: below another view inside the scroll view, and two lazy stacks in turn.

scrollTo

- S15. Anchor `.top`, `.center`, `.bottom` and nil for a row below, above, partly visible and already visible: offsets. The
  reference region with a safe area: the whole frame or the region inside the insets.
- S16. Targets near either end: the offset stops at the end of the content, or goes past it. An anchor outside 0...1.
  Horizontal anchors `.leading` and `.trailing`; `.top` in a horizontal view; an anchor in a view scrolling on both axes.
- S17. A row of a lazy stack not built yet, far down, with rows of varying height: where it lands; which rows get built.
- S18. An identifier that no view has, one that two views have, one given by `id(_:)` to a view inside a row, a `ForEach`
  element id, the id of a section header, and a row of a `List`: the offset after each.
- S19. Two scroll views in one reader with the same id in both, or only in the second; a reader inside a scroll view (the
  reader contains none); nested readers.
- S20. The offset at the moment `scrollTo` returns and after the run loop turns; a call from `onAppear`; a call in the same
  step as the insertion of the target row.

Indicators

- S21. Presence, frame and visibility of the indicator views at rest and after a programmatic offset change: with the
  defaults, with the initializer's indicator flag off, with each of the four visibilities, and with the flag off under a
  modifier that asks for visible indicators. Whether
  the geometry follows the one in [UIScrollView](../UIKit/UIScrollView.md), S23 (thickness 3, 3 from the edge, thumb at least 36).

Updates

- S22. After a scroll, a change of state outside the scroll view, a row inserted above the visible region, rows removed so that
  the content no longer reaches the offset: the offset after each. Whether `body` of the scroll view's owner or of a reader's
  builder runs while scrolling.

Declarations

- S23. The raw values of `Axis.Set` and `PinnedScrollableViews` members, the raw values and order of `Axis`, its
  `description`, the raw types (compile witness), and whether the four `ScrollIndicatorVisibility` values are all unequal.
