<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/ListStyling

Spec memo for what a `List` takes beyond its rows and headers: section footers, row insets, row background and separators, list
styles, the scroll background, content margins, and deleting and moving rows of a `ForEach`. The list itself is in [List](List.md);
what is left out is in [the gaps file](../../known-gaps/SwiftUI/ListStyling.md). What the oracle recorded is under "Oracle answers".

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

All are in `Sources/SwiftUI/ListStyling.swift`. `Section` stores its footer; as with the other initializers ([List](List.md),
"Declarations"), `View` constraints on `Content` and `Parent` are added to what the pages name. `move(fromOffsets:toOffset:)` and
`remove(atOffsets:)` are wholly described by D18 and D19. In `api-docs/SwiftUI.json` the types transcribed whole and the two
collection methods are under `SwiftUI/ListStyling`; `DynamicViewContent` under `SwiftUI/DynamicViewContent`, which is not
transcribed whole; members of `View`, `Section`, `ForEach`, `ModifiedContent` and `ListStyle` under the areas of their types.

## How to observe

- As in [List](List.md), "How to observe": frames by `GeometryReader` and preferences from inside rows, headers and footers; colors at
  sample points of the offscreen drawing; content of one color and fixed size; text in the test font where its size matters.
- A row's background and a separator have no preference of their own: find them by color at sample points, and by the snapshot.
- Separator color and thickness: a tint of a pure color makes the line findable; sample a column of pixels across the boundary.
- Container: `contentInset`, `adjustedContentInset`, `contentSize`, `contentOffset` and the indicator, as in L11 of the List memo.
- The oracle's host cannot deliver a touch ([TouchEvents](../../spec/UIKit/TouchEvents.md)), so a swipe, a tap on the delete button and a
  drag of a row are not recorded there, and `EditMode` is not declared on the target. The calls rest on D15 to D19; the target's own
  tests drive them through the session.

## Oracle answers

All probes are under `SwiftUI/ListStyling`. Numbers are points of the inset grouped style unless said.

### Compilation and edges

- The calls of C1 and the four `Section` initializers compile (`compile_*`).
- `VerticalEdge.RawValue` is `Int8`, `top` 0 and `bottom` 1; the sets are 1, 2 and 3; `allCases` is top, bottom (`vertical_edge_values`,
  `vertical_edge_sets`).

### Rows

- A row's box is the content plus its insets, at least 52 high; the content is centered between the insets. The default insets are 15
  above and below, 16 at the sides; negative insets move the content outward (`insets_zero`, `insets_one_side`, `insets_negative`).
- Of two writes of one edge the one nearer the row stands, a `nil` too; an edge the nearer one does not name takes the outer's. A
  modifier on the `ForEach` or `Section` reaches each row (`insets_edge_form`, `insets_edge_nil`, `insets_nil_and_nested`,
  `insets_on_containers`).
- A header takes insets; its default is 10 above and below, and its box is at least 28 (`insets_header_footer`).
- Separators do not follow the insets (`insets_separator_start`).
- A background fills the whole row, at its own size and centered, cut at the row's bounds; it takes the card's place, so that an
  `EmptyView` leaves no card. `nil` is the default card. It does not change the row's height, and headers and the list ignore it
  (`background_color_card`, `background_sized_view`, `background_nil_and_empty`, `background_on_containers`, `background_geometry_reader`,
  `background_row_height`).

### Separators

- At a boundary the upper row's word for its bottom edge decides, without one the lower row's for its top; the tint follows the same
  order (`separator_hidden_all`, `separator_hidden_one_edge`, `separator_tint_row`, `separator_tint_conflict`, `separator_on_containers`).
- `.visible` adds a line across the card above a section's first row or below its last; in the grouped style they are drawn anyway.
  A plain list draws the line below the last row by default and the one above on request (`separator_visible_outer_grouped`,
  `separator_visible_outer_plain`).

### Footers

- A footer's box has 8 above and 6 below its content and is at least 28 high. In the inset grouped and grouped styles a footer stands in
  place of the 17.5 below its section, as a header stands in place of the 17.5 above. It counts in the content size, and the last
  section then has no 20 below (`footer_heights`, `footer_with_header`, `footer_multiple_and_empty`, `footer_grouped_style`).
- Of a footer of two views the first stands. An `EmptyView` or a false `if` is no footer; a section with a footer and no rows shows it
  (`footer_multiple_and_empty`).
- A footer's text has the header's color, and the environment's font stays nil (`footer_style_light`, `footer_style_dark`). Without a
  font of its own it is in the footnote style in the inset grouped list and the body style in a plain one
  (`SwiftUI/SystemFont/list_footer_default_font`).
- A footer below the viewport counts 17.5 in the content size until it is built, inset grouped and grouped
  (`footer_grouped_style`).
- Outside a list the header, rows and footer are plain children (`footer_outside_list`).
- A plain list lays a footer out as a row (box, estimate of 52 while unbuilt, separator before it), and its header stays at the top
  while the section is under it (`footer_plain_scrolled`).

### Order of building

The bodies of a section's rows run before the header's, with and without a footer, and the footer's after it
(`footer_appear_order`). The target builds
first the rows that are in view under a header of 28 to 52; a row at the lower edge of the viewport is built after its header.

### Styles

- `.automatic`, `DefaultListStyle` and `.sidebar` give the frames of no style; no disclosure mark is drawn in the sidebar's header
  (`style_automatic`, `style_sidebar`, `style_sidebar_combined`, `style_constructors`). The documented mark (D10) is not there.
- `.inset` has no cards: rows 16 from the sides on `systemBackground`, a header with 22 before it, footers as in the grouped styles, no
  line between a section's last row and its footer, nothing below the content, and a header that stays at the top while its section is
  under it (`style_inset`, `style_inset_combined`).
- A plain list has nothing below its content either (`separator_visible_outer_plain`).

A row trait survives `opacity` on the row (`separator_hidden_all`).

### Scroll background and margins

- `.hidden` removes the list's own ground, not the rows'; it is read where the list is, so a write on a row does nothing, and the
  nearer of two writes stands (`background_hidden_*`, `background_placement_scope`, `background_visibility_values`).
- A margin replaces the card's side margin of 16, the 35 above the first section or the 20 below the last. A negative one moves the
  content outward at the top and sides; the one below does not go under 0 (`margins_all_edges`, `margins_negative`,
  `margins_named_edges`). With side margins of 0 the cards are square and the lines are the grouped style's (`margins_zero_and_nil`).
- `scrollContent` and `scrollIndicators` each stand before `automatic` as a whole. Of two writes of one placement the nearer stands.
  Indicator margins shorten the indicator's track and move it in from the side (`margins_placements`, `margins_two_modifiers`).
  `leading` is at the right under a right-to-left layout (`margins_right_to_left`).

### Editing

- `onDelete` and `onMove` leave frames and pixels as they were, and `data` is the collection (`editing_looks_unchanged`,
  `editing_data_collection`).
- `move(fromOffsets:toOffset:)` and `remove(atOffsets:)`: `offsets_move`, `offsets_remove`.

## The swipe and the drag

No probe can record them (E4 to E6). The target takes the least from D15 to D18:

- A drag toward the leading edge on a row with `onDelete` moves the row and leaves a red button, "Delete", in the space. Released past
  37 points the button stays, 74 wide; past half the row the action runs at once (D17). A tap on the button runs it; a tap elsewhere
  closes it and does nothing else.
- A row with `onMove` that has been held for half a second is carried up and down by the finger. Released over another row of the same
  `ForEach`, the action gets the offset moved and the destination of D18; over its own place it is not called.
- The offsets are those of the `ForEach` whose action it is (D15, D16).

## Ended the process

- A non-finite inset or margin.
- `move(fromOffsets:toOffset:)` with an offset outside the collection or a destination outside `0...count`; `remove(atOffsets:)` with
  an offset outside the collection.
- `onDelete` or `onMove` on content that does not give one row for each element.
- A list style other than the ones named above.

## Not probed

The probes are under `conformance/probes/SwiftUI/ListStyling/` and the holdout set.

- The swipe, the button and the drag, as above. A recording of a host that delivers touches would settle them.
- The default font of a footer's text in the grouped and `.inset` styles: the target uses the footnote style, as in the inset grouped
  one. A recording of the frame of an unset footer text in each would settle it.
- A traits modifier below another modifier of the row: the target keeps the traits through every modifier of one view, custom ones,
  `padding`, `frame`, `aspectRatio`, `hidden` and `ignoresSafeArea` among them. A row with
  `Color.red.listRowSeparator(.hidden).hidden()` would settle what iOS does. A container around the view, as a `VStack`, keeps none.
- A header of the grouped style, or a footer of a plain or `.inset` list, that is not yet built: see the estimates above; only the
  grouped styles' footer and the plain footer's row are recorded.

The default footer font is recorded for the inset grouped list (footnote) and the plain list (body). For the grouped and inset styles
it is not recorded ([the gaps file](../../known-gaps/SwiftUI/ListStyling.md)).
