<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ListStyling

Spec memo for what a `List` takes beyond its rows and headers: section footers, row insets, row background and separators, list
styles, the scroll background, content margins, and deleting and moving rows of a `ForEach`. The list itself is in [List](List.md);
what is left out is in [the gaps file](../../known-gaps/SwiftUI/ListStyling.md). The oracle has not run for this memo.

## Scope

What must match is the global frame of rows, headers and footers, the colors at sample points, and the calls the app's closures get,
with their arguments and order. Single pixels of an edge are bounded by PROMPT.md §7.6, "Single pixels in a line of an app". At most
70 public probes.

## Sources

Fetched 2026-12-24, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands
for `https://developer.apple.com/documentation/swiftui`, W for `https://developer.apple.com/documentation/swift`.

| Tag | Page |
|---|---|
| [insets] [insetEdges] | S/view/listrowinsets(_:), S/view/listrowinsets(_:_:) |
| [background] | S/view/listrowbackground(_:) |
| [separator] [tint] | S/view/listrowseparator(_:edges:), S/view/listrowseparatortint(_:edges:) |
| [VE] | S/verticaledge, S/verticaledge/set and the pages of their members |
| [scroll] | S/view/scrollcontentbackground(_:) |
| [margins] | S/view/contentmargins(_:for:), S/view/contentmargins(_:_:for:) and S/view/contentmargins(_:_:for:)-1lt8b |
| [placement] | S/contentmarginplacement and its `automatic`, `scrollcontent` and `scrollindicators` |
| [footer] | S/section/init(content:footer:), init(content:header:footer:), init(header:footer:content:), init(footer:content:) |
| [styles] | S/liststyle, S/view/liststyle(_:), S/insetliststyle, S/sidebarliststyle, S/defaultliststyle, S/liststyle/inset, /sidebar, /automatic |
| [DVC] | S/dynamicviewcontent, its `data`, S/foreach, S/modifiedcontent |
| [delete] [move] | S/dynamicviewcontent/ondelete(perform:), S/dynamicviewcontent/onmove(perform:) |
| [swipe] | S/view/swipeactions(edge:allowsfullswipe:content:) |
| [offsets] | W/mutablecollection/move(fromoffsets:tooffset:), W/rangereplaceablecollection/remove(atoffsets:) |

The pages describe a later SDK than the pinned oracle (iOS 26.2); they write `ContentBuilder` for `ViewBuilder`.

## Documented behavior

### Row insets, background and separators

- D1. `listRowInsets(_:)` replaces the default padding around a row's content; the parameter is optional [insets].
- D2. `listRowInsets(_:_:)` (iOS 26) sets the insets of the named edges only and leaves the default on the others. Of several such
  modifiers for the same edges the one nearer the row wins (the page says that the one lower in the hierarchy overrides) [insetEdges].
- D3. Up to iOS 18 content could grow into its insets [insets] [insetEdges]; the pages name no later version.
- D4. `listRowBackground(_:)` puts a view of the app behind a row; the parameter is optional [background].
- D5. `listRowSeparator(_:edges:)` says whether the separators above and below a row show, for the edges named, `.all` by default. It
  is a preference; the list style decides in the end, and may draw none at some edges, typically the top [separator].
- D6. `listRowSeparatorTint(_:edges:)` colors those separators; `nil` is the style's color. It too is a preference [tint].
- D7. `VerticalEdge` has `top` and `bottom`, `VerticalEdge.Set` has `top`, `bottom` and `all` [VE].

### Section footers

- D8. A `Section` may have a footer view, with or without a header [footer]. `init(header:footer:content:)` and `init(footer:content:)`
  are deprecated after the pinned version. The grouped style sets footers apart more than the plain style does ([List](List.md), D17).

### Styles

- D9. `listStyle(_:)` sets the style of the lists within the view [styles].
- D10. `InsetListStyle`, `SidebarListStyle` and `DefaultListStyle` are also written `.inset`, `.sidebar` and `.automatic`; the last is
  the platform's default [styles]. On iOS the sidebar style shows a disclosure mark in a section header, by which the user collapses
  and expands the section [styles].

### Scroll background and content margins

- D11. `scrollContentBackground(_:)` shows or hides the standard background of the scrollable views within the view, a `List` among
  them [scroll].
- D12. `contentMargins` adds margins to the content of a view such as a scroll view: a length on all edges or on the edges named, or
  `EdgeInsets`. The safe area is inset besides [margins].
- D13. The placements are `automatic` (content and indicators, the default), `scrollContent` (content only) and `scrollIndicators`
  (indicators only). Of several modifiers with the same placement the one nearer the view wins [margins] [placement].

### Deleting and moving

- D14. `ForEach` over random access data with hashable ids and view content is a `DynamicViewContent`; `ModifiedContent` of one with a
  view modifier is one too [DVC]. `data` is the underlying collection.
- D15. The action of `onDelete(perform:)` gets an `IndexSet` of offsets into that collection. It is called after the row has been removed
  from the list, and it has to delete the items itself [delete].
- D16. The action of `onMove(perform:)` gets the offsets moved and a destination offset, both relative to the collection; `nil` disables
  moving [move].
- D17. With `onDelete` alone a row gets a delete action on a swipe, which SwiftUI synthesizes. A row with `swipeActions` of its own gets
  none [swipe]. Swipe actions come from the trailing edge by default; a destructive button is red, and a full swipe performs the first
  action [swipe]. That the synthesized action behaves as these is not said.
- D18. `move(fromOffsets:toOffset:)` moves the elements at the offsets before the element at the destination, which lies in
  `0...count`, keeping their order; a single element moved to its own offset or the next one stays [offsets].
- D19. `remove(atOffsets:)` removes the elements at the offsets [offsets]. SwiftUI's method requires the collection to be a
  `MutableCollection` as well: the oracle's build rejects the call on a `String`.

## Declarations

All are in `Sources/SwiftUI/ListStyling.swift` and trap with their names.

- `DynamicViewContent` with `onDelete` and `onMove`, and its conformances on `ForEach` and `ModifiedContent`.
- The four footer initializers of `Section`. `Section` does not yet store a footer; an implementation has to, and the layout of
  `Section` in `Lists.swift` shows none now. As with the other initializers ([List](List.md), "Declarations"), `View` constraints on
  `Content` and `Parent` are added to what the pages name.
- The `View` modifiers of D1 to D6 and D11 to D13; `VerticalEdge`, `ContentMarginPlacement`.
- `DefaultListStyle`, `InsetListStyle`, `SidebarListStyle` and `.automatic`, `.inset`, `.sidebar`. `ListStyleView` already traps on
  a style it does not know.
- `move(fromOffsets:toOffset:)` and `remove(atOffsets:)`, which the closures of D15 and D16 are written with. They are wholly described
  by D18 and D19 and need no list.
- The raw type of `VerticalEdge` and of its set is on no page read; `Int8` follows `Edge` and is for C2.

In `api-docs/SwiftUI.json` the types transcribed whole and the two collection methods are under `SwiftUI/ListStyling`;
`DynamicViewContent` under `SwiftUI/DynamicViewContent`, which is not transcribed whole; members of `View`, `Section`, `ForEach`,
`ModifiedContent` and `ListStyle` under the areas of their types.

## How to observe

- As in [List](List.md), "How to observe": frames by `GeometryReader` and preferences from inside rows, headers and footers; colors at
  sample points of the offscreen drawing; content of one color and fixed size; text in the test font where its size matters.
- A row's background and a separator have no preference of their own: find them by color at sample points, and by the snapshot.
- Separator color and thickness: a tint of a pure color makes the line findable; sample a column of pixels across the boundary.
- Container: `contentInset`, `adjustedContentInset`, `contentSize`, `contentOffset` and the indicator, as in L11 of the List memo.
- The oracle's host cannot deliver a touch ([TouchEvents](../../spec/UIKit/TouchEvents.md)), so a swipe, a tap on the delete button and a
  drag of a row are not recorded there, and `EditMode` is not declared on the target. The calls rest on D15 to D19; the target's own
  tests drive them through the session.

## Unspecified: confirm with a probe

### Compilation

- C1. `listRowInsets(nil)`, `listRowInsets(.leading, 25)`, `listRowInsets(.init())`, `contentMargins(20)`,
  `contentMargins(.horizontal, 20)`, `contentMargins(.all, EdgeInsets())`, `listRowBackground(nil as Color?)`,
  `listRowSeparator(.hidden, edges: [.top, .bottom])`, `.listStyle(.inset)`, the four `Section` initializers with a footer, and
  `onDelete` followed by `onMove` on a `ForEach` each compile without ambiguity.
- C2. The metatype of `VerticalEdge.RawValue` and `VerticalEdge.Set.RawValue`; the raw values of `top` and `bottom` and of the three
  sets; the order of `VerticalEdge.allCases`.

### Row insets

- R1. Zero insets and insets of 40 on one side, for content 10, 60 wide and high and for flexible content: the content's frame and the
  row height. Whether the least row height of 52 still holds with zero vertical insets, and whether vertical insets add to it.
- R2. `nil` after a value, and two nested `listRowInsets`: which wins. A modifier on the `ForEach` or `Section` against one on the row:
  every row takes it or none, and the inner one wins or the outer.
- R3. The iOS 26 edge form: one edge set, the others at their default; `length: nil`; the form against `EdgeInsets` around it.
- R4. Insets on a header and a footer: taken or ignored.
- R5. Negative insets: the content reaches beyond the row, is clipped, or the value is held at zero.
- R6. The left end of the separator with a leading inset of 0 and of 60: it follows the inset, the text, or stays at 32.

### Row background

- B1. A color as background: it fills the whole row (the card's width, insets included) or only the content's box; its corners in the
  inset grouped style at the first and last row of a section.
- B2. A view smaller or larger than the row: centered at its own size, stretched, or clipped. A background with a `GeometryReader`: the
  size proposed to it. Its `body` and `onAppear`.
- B3. `nil`, and `EmptyView`: the default white card, or no card at all. On the `Section` and the `ForEach`: every row. On the header
  and the list itself: taken or ignored.
- B4. Whether the background changes the row's height (a background taller than the content).

### Separators

- S1. Three rows with `.hidden` on the middle one, for `.all`, `.top` and `.bottom`: which of the two boundaries disappear. A boundary
  where the two adjacent rows disagree: hidden wins, or the upper row, or the lower.
- S2. `.visible` on the edges that the style draws none at: the first row's top and the last row's bottom, in the inset grouped, grouped
  and plain styles.
- S3. A tint on one row: which boundaries take it, and between two tints which wins. The color at the line for an opaque tint and one
  with alpha; thickness, ends and position unchanged. `nil` after a color.
- S4. The setting on the `ForEach`, `Section` and `List`: inherited by rows or not.
- S5. Whether a hidden separator changes a row's frame by a pixel.

### Footers

- F1. A footer 10, 30 and 80 high after two rows, with and without a header: its frame, the space from the last row to it and from it to
  the next header, its leading edge; last section against a middle one.
- F2. A text footer: the font and the color it gets by default, in the light and the dark style, against a text set to those.
- F3. A footer of two views; an `EmptyView` footer and `if false`: the same frames as no footer or not. A section without rows.
- F4. Footers in the grouped and plain styles: space around them, the line above, and whether a plain footer stays at the bottom while
  the list scrolls.
- F5. `Section` with a footer outside a list, in a `VStack`: header, rows, footer in order.
- F6. Order of `body` and `onAppear` of a header, rows and footer at mounting.

### Styles

- Y1. Frames of two sections with headers and footers in `.automatic`: equal to no style set, on this platform.
- Y2. `.inset`: the leading edge of rows and headers, gaps, row height, card or full width, separators and background.
- Y3. `.sidebar`: the same, and what the header shows and its frame; whether a section's rows are there at mounting.
- Y4. `InsetListStyle()` and the two other constructors against the static members.
- Y5. Each of these with footers, custom insets and a row background, as a combination a single default does not predict.

### Scroll background

- H1. `.hidden` on a default and a grouped list over a parent of a pure color: the colors beside, between and above the cards; the cards
  themselves; the plain style's rows; the header's ground.
- H2. `.visible` and `.automatic` against no modifier. An outer `.hidden` with an inner `.visible`: which wins.
- H3. Set on the list's parent, on a row and on the list: where it takes effect. Whether `.background(Color)` behind a list is seen only
  when hidden.

### Content margins

- M1. 30 on all edges, for a list: the first row's top and leading edge, its width, the container's frame, `contentInset`,
  `adjustedContentInset` and `contentOffset`; whether the number replaces the list's default horizontal margin of 16 or adds to it, and
  likewise the 35 above the first section.
- M2. `0`, and `nil` in the optional form: nothing added, or the default margin removed. Edges named (`.top` alone, `.horizontal`):
  the other edges keep their default.
- M3. The three placements: the rows move for `automatic` and `scrollContent` only; the indicator moves for `automatic` and
  `scrollIndicators` only. The indicator's frame after a small scroll.
- M4. Two modifiers of one placement, and of two different ones: which wins for each edge. On a parent of the list against on the list.
- M5. `EdgeInsets` under a right-to-left layout: leading is at the right.
- M6. A negative length.

### Deleting and moving

- E1. A list with `onDelete` and one with `onMove`, against the same without: equal frames, snapshot and `body` counts, or not.
- E2. `data` of a `ForEach`, and after `onDelete` and `onMove`: the same collection.
- E3. `remove(atOffsets:)` with no offsets, several, and the ends; `move(fromOffsets:toOffset:)` with several offsets and a destination
  inside them, at `0` and at `count`. An offset out of range ends the process or not.
- E4. The delete button after a swipe: its title, width, color and frame, how far the row moves, whether a full swipe deletes at once,
  and what closes it. No probe of the oracle can swipe; a probe can only tell whether the row's accessibility element offers a delete
  action in the probe's host, and what calling it does.
- E5. After a delete: the order of the closure, the data change, `onDisappear` of the row and the rows' `body` evaluations.
- E6. Whether a row can be dragged to a new place by a long press outside edit mode, and the destination offset for a move downwards.
- E7. `onDelete(perform: nil)`: no swipe at all. A static row beside a `ForEach` with `onDelete`: the static row does not swipe. Offsets
  in a list of two `ForEach`: relative to each one's data.

## Not probed

The probes are under `conformance/probes/SwiftUI/ListStyling/` and the holdout set. Not probed: a swipe, the delete button and a drag
(E4 to E6 beyond the accessibility action, which is asked for), an offset out of range in E3, and body counts in E1 and E5.
