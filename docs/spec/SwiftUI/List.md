<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/List

Spec memo for `List` over identified data and over static content, with `Section` headers and `ForEach`, in the default and the grouped style.
Evaluation and identity are in [ViewCore](ViewCore.md), size and place in [Layout](Layout.md), a row's text in [Text](Text.md), scrolling in
[UIScrollView](../UIKit/UIScrollView.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/List.md).

The oracle has recorded public List probes. The observations below supplement the documented behavior.

## Scope

What must match is the global frame of each row and header, the scrolling container, the structural snapshot, and the `body` counts after each step, for views whose
updates come to rest and for ordinary sizes. Feedback that does not come to rest, and non-finite or degenerate input, are outside the bound; the gaps file holds them. The
set of probes closes after the second review round.

## Sources

Fetched 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [List] [L.static] | S/list, S/list/init(content:) |
| [L.data] [L.range] [L.id] | S/list/init(_:rowcontent:)-3vn6i, S/list/init(_:rowcontent:)-9jce2, S/list/init(_:id:rowcontent:)-4s0aj |
| [lists] [display] | S/lists, S/displaying-data-in-lists |
| [Section] [S.content] [S.header] | S/section, S/section/init(content:), S/section/init(content:header:) |
| [S.key] [S.string] [S.old] | S/section/init(_:content:), S/section/init(_:content:)-3saon, S/section/init(header:content:) |
| [FE] | S/foreach |
| [LS] [listStyle] | S/liststyle, S/view/liststyle(_:) |
| [auto] [Default] | S/liststyle/automatic, S/defaultliststyle |
| [grouped] [Grouped] | S/liststyle/grouped, S/groupedliststyle |
| [insetGrouped] | S/liststyle/insetgrouped |
| [minRow] [minHeader] | S/environmentvalues/defaultminlistrowheight, S/environmentvalues/defaultminlistheaderheight |
| [insets] [separator] [rowSpacing] [sectionSpacing] | S/view/listrowinsets(_:), S/view/listrowseparator(_:edges:), S/view/listrowspacing(_:), S/view/listsectionspacing(_:) |
| [HIG] | https://developer.apple.com/design/human-interface-guidelines/lists-and-tables |
| [W10160] | https://developer.apple.com/videos/play/wwdc2023/10160/ (transcript, "Demystify SwiftUI performance") |
| [trees] | [docs/first-app-trees.md](../../first-app-trees.md), the oracle's recording of the first app's launch |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2): they write `ContentBuilder` for `ViewBuilder`, and [S.old] is deprecated from 27.3, so it is
current here.

## Documented behavior

### Rows

- D1. A list shows its rows in one column, from top to bottom [List] [lists].
- D2. `List { ... }` takes its rows from the views written in it [List]. Single views and `ForEach` may be mixed in any number and order [lists].
- D3. `List(data) { ... }` has rows for the elements, identified by `Identifiable` or by the key path given [L.data] [L.id]. Its content is a `ForEach` over the same data, as the
  constraint in the declaration says. The form for a range of integers is the same with the integer as id [L.range].
- D4. The ids have to be unique [display]. Changes of the data, such as insertion, removal and a move, are matched by id [display].
- D5. A `ForEach` in a list makes as many rows as it has elements times the views that each element gives [W10160]. An element whose content is an `HStack` is one row [W10160]; one whose
  content is a false `if` gives none [FE].
- D6. The list reads all ids of the data at once, and makes the rows on demand: those in the visible region and a buffer whose size the system chooses [W10160]. More come into
  being while scrolling [W10160]. Where the number of views per element is not constant, all rows have to be built to learn the ids [W10160] [FE].
- D7. The height of a row is that of its content with the row's insets, and at least `defaultMinListRowHeight` [minRow]. No page gives the value of either.
- D8. Up to iOS 18 the content of a row could grow a little into its insets [insets]. The page names no later version, so on the pinned one the insets should be kept exactly (L3).
- D9. On iOS a list in its default configuration draws a line between rows [display]. The style decides at which edges a line is drawn; the top edge is the typical one without [separator].

### Scrolling

- D10. A list scrolls when its rows do not fit [lists] [display]. Whether it is a scrolling container when they do fit is not said.

### Sections

- D11. `Section` groups content in a list, with a header if one is given [Section] [display]. A `ForEach` may make the sections and another the rows in each [display] [W10160].
- D12. The header may be any view [S.header] [S.old], or is a `Text` made from a key [S.key] or a string [S.string]. Key and string differ as they do for `Text` ([Text](Text.md), D1 and D2); that a
  key is looked up is said of the title [S.key].
- D13. A header's least height is `defaultMinListHeaderHeight`; it is `nil` by default, and the system chooses then [minHeader].
- D14. There is spacing between rows and between sections, each with a default of the system [rowSpacing] [sectionSpacing]. No page gives the values.

### Styles

- D15. `listStyle(_:)` sets the style of all lists in the view it is called on [listStyle] [List].
- D16. With no style, SwiftUI picks one by the platform and by the kind of view the list is in [List]. `DefaultListStyle` is the platform's default [Default] [auto]. No page says which it is on iOS.
- D17. The grouped style sets sections apart by larger headers and footers than the plain style has [grouped], and by more space [HIG]. `.grouped` and `GroupedListStyle()` are the same [Grouped].
- D18. The inset grouped style has one background that runs behind a section, around both sides of its rows [insetGrouped]. The style itself is left out; the statement helps to read what the default looks like (L1).

## Recorded by earlier items

[trees] holds one list, at the launch of the first app: the default style, two rows, no section header, in a navigation stack with a large title and a search field, on a
screen of 402 by 874 points. The recording gives frames and public class names only; which node is which is read from the frames here and is an inference.

| Node | Frame | Class |
|---|---|---|
| the container | 0, 0, 402, 874 | private |
| a background in it, far larger than the content | -16, -1580, 434, 3696 | private |
| the two rows | 16, 168, 370, 90 and 16, 258, 370, 90 | private |
| in each row, two children of the row's frame | as the row | private, the first with one `UIView` in it, the second with one private child |
| the line between the rows | 48, 257, 322, 1 | private |
| the vertical indicator | 396, 739, 3, 46 | private, with one `UIView` in it |

So in that setting the rows are 16 points from both sides and touch each other, the line lies over the last point of the upper row, from 32 points inside its leading edge to 16 inside its trailing
edge, and the first row begins where the region of the bar and the title ends. The public classes below the list are `UIView` and, in the effects at the top and bottom edge, `UIImageView`; every other class is
private. The edge effects (frames with heights 170.8 and 140.8) belong to the bars of that app and need not exist for a list alone.

Not shown there: headers, the grouped style, rows that scroll, a list without navigation, and whether the container is a `UIScrollView` (L10).

## Declarations

- Declared before: `List.init(content:)`, `List.init(_:id:rowContent:)`, `List.body`, `Section.init(header:content:)`, `GroupedListStyle`, `ListStyle`, `View.listStyle(_:)`.
- Added with entries: `List.init(_:rowContent:)` for identifiable data and for a range; `Section.init(content:)`, `init(content:header:)` and the two `init(_:content:)` for a key and a string;
  `ListStyle.grouped`. Each now has a positive compile probe in this area.
- The pages of the `Section` initializers name only `Parent` and `Footer` in their constraints. `Content : View`, and `Parent : View` for a header closure, are added, since the pinned `ViewBuilder` requires
  them, as the goldens for `ForEach` and `Group` show ([FirstAppInventory](FirstAppInventory.md)). To be confirmed (C1).
- The string form of `Section.init(_:content:)` is marked as disfavored on the target, as `Text.init(_:)` is, so that a literal makes a key. That a literal does so in Apple's SDK is C2.

### Which area the entries are under

`SwiftUI/List` keeps the entries of `GroupedListStyle`, which is whole. The types that are not transcribed whole go to areas that are not targets:

| Area | Entries |
|---|---|
| `SwiftUI/ListType` | `List`. Its own name would be `SwiftUI/List`, which is the target area of this item, so it has another, as `Text` has |
| `SwiftUI/Section` | `Section` |
| `SwiftUI/ListStyle` | `ListStyle` |

`listStyle(_:)` is under `SwiftUI/View`, and `ForEach` under `SwiftUI/ForEach`, as before.

## How to observe

- Mount in a hosting controller in a window, as the probes of ViewCore, Layout and Controls do. Put a `GeometryReader` in the background of each row's content and of each header, and collect the frames by a
  preference keyed by id. The content's frame is not the row's: the row's background and insets show in the snapshot and in the differences between neighbors.
- Do preferences leave the list at all? Settle this first, with one row (L2). If they do not, write the frame into an object of the probe from inside the row, and say so here.
- Use content of fixed size, such as a color in a frame, so that no system font enters. A flexible color (`Color` without a frame) with a fixed height shows the width a row offers. For text use the test font by
  `Font.custom(_:fixedSize:)` ([Text](Text.md), "How to observe"). What depends on the system font, such as a header made from a title, goes under the tolerance of `SystemFont/`.
- Reach the container with public API only: walk `subviews` from the hosting view and test `as? UIScrollView`. Record how many there are, then `frame`, `contentSize`, `contentOffset`,
  `contentInset` and `adjustedContentInset`. Scroll by `setContentOffset(_:animated: false)` on it. Do not name a private class and do not call a method found by name. `UICollectionView` and
  `UITableView` are not declared on the target, so a probe that names them does not build there.
- Wait with `ProbeRunLoop` until the changes have ended: an update of the data may animate. Record frames and counts after it has come to rest.
- Keep rows few enough to fit on the screen unless the question is about scrolling, so that the buffer of D6 does not enter the counts.

## Unspecified: confirm with a probe

### Compilation

- C1. Whether the `Section` initializers accept content that is no `View`; expected: rejected, by the builder.
- C2. Which overload `Section("a") { ... }` takes: the key or the string. A key that a table translates, if the probe can give one, or the same comparison as for `Text`.
- C3. `.listStyle(.grouped)` and `.listStyle(GroupedListStyle())` both compile.

### Rows in the default style

- L1. The frames of the content of three fixed rows (40 by 20, 100 by 60, 40 by 44) in a list without navigation: the leading edge, the height of each row, the first row's top. Candidates for the leading edge: 16 (a plain list), 32 (an
  inset group with 16 inside), or 36. For the top: the safe area's edge, or a gap below it such as 35.
- L2. Whether a preference set in a row, and one set in a header, reaches a reader outside the list, and whether the values of several rows are combined in row order.
- L3. The least height of a row (a content of 10 points): 44, or 52, or the content with its insets. From which content height the row grows, and the insets above and below it then.
- L4. The width offered to a flexible content, and the place of a narrower one: leading, centered. Of a content of a fixed width wider than the row.
- L5. The height a row offers: content that is flexible in height, such as a `Color` without a frame: the least height, the ideal size with insets, or more.
- L6. Content of several views in one row: `HStack` and `VStack` as one row each, and a custom view whose `body` is a tuple of two: one row or two. Likewise `Group` of two, and an element of `ForEach` with two views (D5: two rows).
- L7. `EmptyView`, a false `if` and an empty `ForEach` among rows: no row, or one of the least height. An `EmptyView` in an element of a `ForEach` likewise.
- L8. Two rows of which one has a frame whose height is no whole number of pixels: whether the row's height is rounded to the pixel, and how.
- L9. `List(data)`, `List(data, id:)`, `List(range)` and `List { ForEach(data) }` of the same rows: equal frames, counts and snapshot, or not.

### The container

- L10. Whether the snapshot of a list holds a `UIScrollView` by `as?`, how many, and at which depth. The frame: the whole screen as in [trees], or the region inside the safe area.
- L11. `contentSize` for a list that fits and for one that does not; `contentInset`, `adjustedContentInset` and `contentOffset` at rest. Which of the space above the first row and below the last is content and which is inset.
- L12. The size of a list in a smaller frame, in a `VStack` beside a fixed and beside a flexible view, and its ideal size where nothing bounds it (`sizeThatFits(in:)` of the hosting controller): all of the space, or the content's height.
- L13. The frames of rows after `setContentOffset` by 100 points: moved by it, or stale until the next layout. Which rows exist after scrolling to the end and back, for 100 rows of 44 points.
- L14. How many row bodies are evaluated at mounting for 100 rows: all, the visible ones, or the visible ones and how many more. The buffer is no documented number, so record the count and the set of ids.
- L15. The structural snapshot for one row and for three: the number of views, their frames, the order of rows and lines, and what is there for an empty list. What lies between the hosting view and the container.
- L16. The lines between rows as the snapshot shows them: the frame of each, with content that begins further right (a color after a spacer, and a text), and none after the last row.

### Sections

- S1. Two sections with headers of fixed height (20 and 60) and two rows each, in the default style: the frames of headers and rows; the distance from a section's last row to the next header, and from a header to its first row.
- S2. The least height of a header (content of 5 points), and its insets: equal to those of a row or not. The leading edge of a header against that of the rows' content.
- S3. Sections without a header: the distance between them, and whether an `EmptyView` as header gives the same as no header.
- S4. Rows outside any section before, between and after sections: a section of their own, with the spacing of S3, or part of a neighbor.
- S5. An empty section, with and without a header: whether it takes height.
- S6. `Section(header:content:)`, `Section(content:header:)`, and a title against a `Text` as header: equal frames, and equal `\.font` read inside the header. Whether the header's environment has a font, a text case or
  a foreground of its own: read what is declared.
- S7. A header while its section scrolls: whether it stays at the top (as in a plain list) or scrolls away. In both styles.
- S8. Sections made by a `ForEach`, with a nested `ForEach`, against the same written out: equal frames and snapshot.
- S9. A section inside a section, and a `Section` outside a list, in a `VStack`: its header and rows as plain children in order, or nothing of the header.
- S10. A header of two views, and a custom view whose `body` is a `Section` in a list: recognized as a section, or one row.

### The grouped style

- G1. Every frame of L1, L3, L4, S1 and S3 again with `.grouped`: whether rows reach from side to side, the leading edge of the content (16 or 20), the top gap and the distance between sections.
- G2. The style set on a container of two lists, and an inner style against an outer one: the inner one wins, as for other environment settings, or not.
- G3. The container's `contentSize`, insets and snapshot against the default style, and the lines at the top and bottom of a section, which the default does not show in [trees].
- G4. A change of the style by state is left out, since the type of the view changes with it.

### Updates

- U1. `body` counts of the owner, of each row and of a header at mounting: 1 for each, or more from a measuring pass.
- U2. The owner's state changes but no row's input does: which rows are evaluated. With rows that are custom views with a plain `Int`, so that the rule of ViewCore predicts none.
- U3. One element's value changes with its id kept: the frames and the counts, where the row keeps its height and where it grows. The rows below move.
- U4. Insertion at the front, in the middle and at the end, removal, and reversal of the order: the frames, the counts of each row, and whether the `@State` of a row stays with its id.
- U5. A row whose own state changes its height: whether the rows below move, and who is evaluated.
- U6. A section added or removed by a condition, and a header whose input changes.
- U7. The `@State` of a row scrolled out of sight and back, in a list of 100 rows: kept or new. Likewise how often `onAppear` and `onDisappear` are called for it.
- U8. The content offset after an insertion above the visible rows: kept as a number, or the visible row kept in place.
- U9. The order in which `onAppear` of the owner and of the rows is called at mounting.

## Public probe coverage

Each mounted probe records the counts of the views it instruments, the outer preference's order and frames, the most recent locally delivered frame per content identifier, the scroll containers' depths and geometry, and the structural snapshot. Local readings are retained after a row leaves the screen, so they are last-delivered readings. The outer preference is recorded separately to establish L2. UIKit traversal tests the public `UIScrollView` class and snapshots use ProbeKit's public-class representation.

The public set includes fixed, flexible, fractional and empty row content, the four collection/static constructor forms, compound children, headers and headerless sections, nested sections and nested collections, grouped style and its propagation to two lists, bounded and sibling layouts, fitting, and scrolling with both styles. Updates cover an unrelated owner change, changed row height, insertion at each position, removal, reversal after a local state change, a row-local height change, conditional sections and changing headers, and insertion above the visible region. A long list records state and appearance of a particular row after scrolling away and back.

The holdout set (under `conformance/holdout/`) samples the same behaviors with alternate inputs: fixed and fractional rows, minimum height in grouped style, width proposals, empty children, identified data, grouped and headerless sections, nested collections, compound headers, bounded layout and fitting, scrolling, and state through reversal.

## Not probed

- C1: the positive compile probes constrain the resulting types. A deliberately rejected builder expression cannot remain as an executable probe because it prevents the oracle from building the area. The negative diagnostic remains open.
- C2: the SystemFont title probe compares an interpolated literal, explicit key, stored string and explicit Text header with a French locale. A translated literal still needs a localization table in the main bundle. Section's title initializer takes no bundle argument, so a separate fixture bundle cannot supply its lookup.
- G2: propagation through a parent of two lists is covered; competing styles need another in-scope distinct style.
- L15/U7: the longer scroll round trip records a sequence consistent with backing-view reuse, including frames that belong to rows that have already left the viewport. Which particular backing is retained when several are available is still open.
- U6: the settled conditional section probe records body counts after reinsertion, but does not read local state after reinsertion.
- U8: insertions and removals above the viewport are recorded ([Cells](#cells)). Several at once, moves, and changes of a measured height out of sight are not covered.

The review set is closed. These questions remain open in the area rather than requiring further probes in this item.

## Oracle observations used by the implementation

- L1–L4 and G1: `fixed_rows`, `grouped_fixed_rows`, `minimum_height` and `width_proposals` record a 35-point initial gap, a 52-point minimum row height, 30 points of vertical padding, and content leading edges of 32 and 16 points respectively. A content wider than the available width is centered.
- L2: `fixed_rows` records identical local and outer frames in row order. `section_headers` records row preferences first and header preferences afterward.
- L5: `flexible_height` records 22 points of content height in a minimum-height row.
- L8: `fractional_height` records fractional content sizes and pixel-aligned row frames.
- L10–L12: `fixed_rows`, `bounded_list` and `unbounded_fit` record a scroll view at depth two. A full-screen list has 62 and 34 points of adjusted vertical inset, and a bounded centered list has zero inset. The fixed rows' content extent includes 20 points after the last row. The fitting result for a 300 by 2000 proposal is 300 by 2000.
- S1–S3: `section_headers`, `minimum_header` and `headless_sections` record a minimum 28-point header, 20 points of header padding, and 35 points before headerless sections. The subsequent explicit header begins 17.666667 points after the preceding section.
- S9: `section_outside` records the header followed by the rows with normal vertical stack spacing.
- L15 and G3: `fixed_rows` and `grouped_fixed_rows` record private background, row wrappers and separators with public UIView backing children. The grouped snapshot also records full-width boundary separators. `separator_alignment` records the separator at x = 32 even where the marked content begins at x = 77. `empty_list` records zero content height and a white container.
- C1/C3: `compile_section_content`, `compile_section_header`, and `compile_style_grouped` record successful compilation of the positive cases. The non-View rejection and localization distinction are still unrecorded.
- L9: `identified_data`, `keypath_data`, `range_data` and `foreach_data` record data-based and static ForEach rows using the same insets and height rules.
- S6/G2: `header_initializer` records the fixed-size header supplied by the value initializer, and `style_inheritance` records two grouped lists beneath a common style modifier.
- L6–L7: `expanded_content`, `custom_tuple` and `empty_children` record individual rows for tuple and group elements, one row each for stacks, and no row for empty children.
- S10: `multiple_header_views` records the first header child's body and frame only. `nested_sections` records the inner header and inner row as ordinary rows of the outer section.
- U1–U5 and U9: `owner_update`, `changed_height`, `identity_reversal`, `insertion_front`, `insertion_middle`, `insertion_end`, `removal` and `row_state_height` record the owner appearing before rows, with row appearance in reverse mounting order. On insertion and reversal the frames follow the data while preferences and backing-view order follow the existing mounted identities, with new identities appended.
- L13–L14 and U7: `scroll_rows` records 11 initial bodies out of 100 (44-point content, 74-point rows). The initial content height is 5497, consistent with 52-point estimates for the 89 unmeasured rows. The next scroll brings row 11 into existence and raises the content height by 22. A jump to the end retains the previously measured sizes and instantiates new rows. The initial indicator thumb is 7 points high at global y = 802. After the first scroll it is 116.333333 points high at y = 78.333333, consistent with the UIKit UIScrollView memo’s track calculation using the extent before the new rows were measured. `scrolled_state` records disappearance on scrolling away and reappearance on return.
- S7: `scroll_header` and `scroll_grouped_header` record that the header scrolls out of the visible preference set in both styles.

## Second-round oracle observations

- L5: `multiline_text_rows` records content heights of 20, 100 and 60 for the short, wrapping and explicit-break rows. The width of each marked content is 85. These rows grow beyond the 22-point minimum content proposal. The scroll view is 240 points wide and full-height, with the initial indicator thumb at global y = 830 instead of 802 in a full-width list.
- L14: `scroll_static_rows` records 11 initial bodies out of 32 independent rows. Its initial extent is 1961 points, consistent with the 74-point measured rows and 52-point estimates also used for collections.
- S6: `header_font_environment` records a nil environment font in default rows and headers, and the title font when explicitly applied to a header. The two row bodies are evaluated before the two header bodies. `SystemFont/list_section_titles` records nearly equal header heights for the four title forms, and a 94-by-20.333333-point frame for the explicitly measured Text header. It does not establish the localization of a translated literal.
- L14/S8: `scroll_generated_headers` records three initial header bodies, ten row bodies and nine row frame readings in a collection of twelve sections of four rows. The initial extent is 3237.5 points. After scrolling to 1600, two more header bodies and twelve more row bodies have been evaluated. The return trip does not reevaluate the earlier bodies. A model consistent with the initial extent uses an unmeasured header estimate of the pixel-aligned half-section gap and measures a row that leaves the viewport when the newly measured headers grow. The backing view for this additional row remains in the snapshot even though the row does not supply a preference frame. The oracle records its estimated height of 52 at global y = 880.666667 on mounting, and the later prefetched backing at y = 835 after scrolling. The implementation retains an estimated backing frame, using the current section’s header growth on mounting and accumulated header growth during scrolling, while keeping the measured content size for subsequent layout.
- S1/U8: successive header frames in `scroll_generated_headers` and `list_section_titles` are consistent with accumulating the half-section gap of 17.5 points before aligning their origins to pixels. `insertion_variable_heights` records offsets of 650, 596 and 559. The respective decreases of 54 and 37 are the difference between the 52-point unmeasured row estimate and the 106- and 89-point heights of the rows before the first row whose middle is in the bounds ([Cells](#cells)).
- U4/U6: the updated `removal` and `section_updates` still record a backing UIView for an outgoing row after the longer settling wait. The latter records one evaluation each of the removed row and header after reinsertion. The target retains the backing for possible reuse and retains the conditional section's evaluated subtree.
- L15/U7: `scroll_round_trips` preserves backing-view order after the short excursion and return. After the longer excursion the snapshot records a more complex reuse order. This establishes that leaving the preference viewport does not itself remove a backing view.

## Collection links at app launch (M14)

The `launch` step of `apps/clean-architecture-swiftui/recorded-trees.json`
records a collection `List` whose rows are value-based `NavigationLink`s with
stacked text labels. In the common row container the children at indices 2
and 3 each contain one public `UIView` leaf at relative path
`children[0].children[0]`, in that order, with window frames
`[16,168,370,90]` and `[16,258,370,90]`. The next child, at index 4, is
recorded as `<private>` with window frame `[48,257,322,1]`. No public
`UIImageView` is a descendant of either row. This establishes the recorded
row backing sequence and the position of the private separator in this
launch configuration. It supplies no public separator or row image frame.

The public `SwiftUI/NavigationStack/link_list_row` golden uses a static list
with one value link and one non-link row, each with fixed-height colored
content. It records a 22-point difference in their label widths and two
public row backings. The width difference measures space reserved in the
layout and does not specify the class or frame of an image view.

A separate oracle recording of a collection of links with stacked text
labels in a window scene at rest could establish whether another
configuration exposes public separator or disclosure nodes, including their
classes, hierarchy order and frames. The M14 item expressly excludes adding
or changing probes and limits its evidence to the existing launch recording
and goldens. This observation remains unverified and is listed in the
[collection-links gap](../../known-gaps/SwiftUI/List.md#collection-links-in-an-app-root-m14).

The private separator geometry is also supported by the public
`multiline_text_rows` snapshot: the first two lines have list-local frames
`[59.5,86,148.5,1]` and `[34.5,216,173.5,1]`. With the centered 85-point
text frames recorded by the probe, those leading coordinates are consistent
with the actual text's leading edge. `separator_alignment` instead has
colored content after a spacer and retains the default 32-point inset.
The target uses the first rendered text's leading edge for the inter-row
separator, clamped to the default insets, and retains the default inset
when there is no text. Section boundary lines retain their full width.
Multiple independent text alignments in a single row, text in a background
or overlay, and right-to-left separator placement remain unverified.

## The section card's corners

`card_corner_profile` and `card_corner_clips_fill` draw a two-section default-style list (three rows, then one, each 370 by 70) offscreen
and record where the card color starts at its corners; `card_corner_row_heights` records the same for rows 52, 64, 74, 120 and 130 high.
`card_after_leading_removal` and `card_after_trailing_removal` draw a card after its first or last row is removed.

- The four outer corners of a card have one profile, whether its section has one row or several. Between two rows the corners are square.
- A fill that reaches beyond its row is cut at the card's sides and by the same corner profile.
- After a removal the remaining card is rounded at both ends, and nothing is painted where the removed last row ended.
- The profile depends on the row's height. On the rows 120 and 130 high it is symmetric and begins 30.666667 points from the corner on the
  first pixel line along either edge. Along the side edge it begins 29.333333 points down on a row 74 high, 28 on 70, 25.666667 on 64 and 23
  on 52, while along the top edge the first pixel line keeps 30.666667. On the diagonal it starts 7.666667 points in at every height.
- No view of the window carries a corner radius for it; the only one is the scroll indicator's 1.5.

The target clips every row of the default style to its bounds, without the outer corners where the row begins or ends its section. A corner
is three cubic curves of radius 26 from the side edge to the top edge. A row whose half height is shorter than the curve's 1.540898 radii
moves the first seven control points, each in proportion to the shortfall. The points and the proportions are fitted to the recordings above
(`SectionCardCorner` in `Sources/SwiftUI/ViewCore.swift`), and with them every recorded line of the six heights is reproduced at three pixels
a point. No page or public source gives the curve, so it is a model of these recordings, not Apple's definition. The grouped style stays
square, and the backing the target keeps for a removed row paints nothing.

## Section header text (M14)

`PlainListStyle` (`.plain`) and `InsetGroupedListStyle` (`.insetGrouped`) are list styles that conform to `ListStyle`
(https://developer.apple.com/documentation/swiftui/plainliststyle, https://developer.apple.com/documentation/swiftui/insetgroupedliststyle,
https://developer.apple.com/documentation/swiftui/liststyle/plain, https://developer.apple.com/documentation/swiftui/liststyle/insetgrouped;
read 2026-12-22). The pages read give no font or color for a section header, so both are for the oracle. This item declares the two styles;
the earlier statements that leave them out describe the items before it.

Eight probes under `SwiftUI/SystemFont`, `list_header_*`, ask it. A title-string header can carry no measurement of its own, so each header is
read from its region alone, drawn at the screen's scale of 3 in a window only as tall as the rows need: the box of what differs from the background between two measured rows, the darkest point in it (the
lightest in the dark style) and a background point beside it.

- Font, one probe per style, light: the box of a string header and of a `Text` header, the `Text` header's frame, and the boxes and frames of
  the same string as rows in the body, headline, subheadline and footnote styles and in system 17 and 13 points, regular and semibold.
- Color, per style and appearance: string header, `Text` header, and `Text` headers set to `.primary` and `.secondary`.
- App settings, per style, light: a `Text` header with its own title font and red foreground; then the title font, and separately the red
  foreground, set on the list, for a string and a `Text` header.

The holdout set samples the hand-set fonts and the app's own settings with other strings, fonts and colors. It has no
sample of the unset color.

### Oracle answers

The goldens of the `list_header_*` probes, recorded after the questions above, answer them for both styles.

- Font: a string header and a `Text` header draw the box of a `.headline` row (`list_header_font_inset_grouped`, `list_header_font_plain`: the `Text` header's frame is 152.333 by 20.333, as
  `.headline` and system 17 semibold; body is 145.667 wide). No case is changed. `header_font_environment` shows that the header's environment font stays nil, so this is the default of its text, not an
  environment value.
- Color (`list_header_color_*`): an unset header is (133, 133, 139) on (242, 242, 247) in the inset grouped style, (138, 138, 142) on white in the plain style, and (141, 141, 147) on black in the dark
  style of both, which is `secondaryLabel` over the background. A `Text` set to `.primary` looks the same, and `.secondary` is `tertiaryLabel` over the background.
- The app's settings (`list_header_settings_*`): a font or foreground set on the header's `Text` or on the list replaces the default.
- Plain style: rows and headers begin 16 points from the side, a header has 22 points before it, the first included, and 10 around its text as in the inset grouped style; the background is white.
  A separator closes a section's last row, 16 points from both sides: the version of `list_header_color_plain_dark` drawn at scale 2 recorded part of it in a
  header's box; the present probe starts its regions below it.

The target follows these: a header's text is in the headline font and one label level below other content, a font or foreground of the app replaces the default, and `.red` is `systemRed`. The color
scheme of hosted content follows `overrideUserInterfaceStyle` of its view or of one above it. A shape that is given no paint takes the foreground style, without one the label color of its place and color scheme.

### Ended the process

- `Font.system(size:weight:design:)` with a size that is not finite or not above zero, or with a design other than the default.
- The `ShapeStyle` colors other than `.black`, `.clear`, `.red` and `.white`, whose values no source read here gives, and the `Font.Weight` members `ultraLight`, `thin`, `medium`, `heavy` and `black`.
- `foregroundStyle(_:)` with a style other than a `Color`, `.primary` or `.secondary`; `.secondary` over a color set around it; `fill(_:style:)` with a hierarchical style.

Not probed, with what the target does:

- A section without a header in the plain style: no space before it. A list with such sections in the plain style would settle it.
- A separator before a plain section's first row: none. A snapshot of a plain list would settle it.
- The row background of a plain list in the dark style: `systemBackground`. A sample point of a dark row would settle it.
- A header of a section nested in a section, which is an ordinary row: it keeps the header's font and color. A recording of its text would settle it.
- Under a dark style, the colors of the search field, `ProgressView` and a segmented `Picker`: the target draws the [dark colors named in the gaps](../../known-gaps/SwiftUI/Appearance.md#the-dark-style). A dark snapshot of each would settle it.
- `.secondary` outside a list header: `secondaryLabel`, one level below the label as in a header. A sample point of such a text would settle it.
- An unpainted shape in a list header: the header's color. A sample point of such a shape would settle it.
- `.primary` over a color set around it: that color. A sample point of such a text would settle it.
- `.red` in the dark style: the dark `systemRed`. A dark sample point of red text would settle it.

## A linked row's disclosure mark

`NavigationStack/link_list_row` records that a link in a row reserves 22 points beside its label. The five probes below draw rows of a
`NavigationStack` list offscreen at three pixels a point and read the mark from the pixels of the row's card.

- A linked row has a mark and a row without a link has none (`link_mark_row_heights`).
- Its box is 7 by 12 points, centered vertically on the link's content at every recorded height. It ends 18.333333 points inside the card's
  trailing edge from left to right (`link_mark_row_heights`) and 18.666667 from right to left (`link_mark_right_to_left`), and it points away
  from the leading edge.
- Its color is that of `UIColor.tertiaryLabel` over the card, in the light and the dark style (`link_mark_row_heights`, `link_mark_dark`).
  A `nil` value and a disabled link draw it at half that strength; a value without a destination does not (`link_mark_inactive_links`).
- A link that is part of a row fills the width left to it, so that its mark stands at its trailing edge and its label at its leading edge: one
  between two colored views, and each of two stacked links (`link_mark_partial_rows`).
- In the dark style the ground is black and the card (28, 28, 30), the colors of `systemGroupedBackground` and `secondarySystemGroupedBackground`
  (`link_mark_dark`).

The target draws in that box, as a layer rather than a view, the icon that the table of `Sources/UIKit/SystemIcons` gives `chevron.right`,
from Material Symbols (PROMPT.md §2.2 item 10), mirrored from right to left.

| Probe | Question |
|---|---|
| `link_mark_row_heights` | box, strongest color and tip side in cells whose content is 14, 44 and 100 high, and no mark in a plain row |
| `link_mark_right_to_left` | the same from the leading 40 points with a right-to-left layout direction |
| `link_mark_dark` | color, box and card in the dark style |
| `link_mark_inactive_links` | a `nil` value, a value with no destination, and a disabled link, beside an enabled one |
| `link_mark_partial_rows` | marks of a link between two colored views, and of two links stacked in one row |

A box is that of the pixels standing out from the card by at least half as much as the strongest one, so that it does not turn on how an edge is
anti-aliased. The direction is recorded only as the side on which the middle third of the box lies against the other two thirds, and no profile
of pixels is kept: the target's mark is an icon of another set, and a system drawing is not compared pixel by pixel. The holdout set samples light
rows of other content heights in both layout directions; it does not sample the dark style, inactive links or links that are part of a row.

Not probed: the mark's color in a disabled row under the dark style (the target halves it there too), the mark of a link that is a section's
header, and of a link holding a `Text` beside other content. In the dark style `SwiftUI/Appearance/dark_lines_grounds_points` records
a separator of (56, 56, 59) and a black empty list, as the target draws them.

## The background in landscape (M14)

A list's background (`systemGroupedBackground`, or `systemBackground` for the plain style and an empty list) goes on past the safe area on
every side where the list meets it, to the edge of the screen or of the sheet that hosts it, while rows, titles and separators stay between the
insets. This holds for a list alone, in a `NavigationStack`, on a pushed screen, in a tab and in a sheet. At the sides the list's scroll view
itself reaches the screen's edge, and reports the side insets in `safeAreaInsets` but not in `adjustedContentInset`
(`SwiftUI/List/indicator_landscape`); a `ScrollView` that only goes down does the same (`indicator_scroll_view`). The rest the target draws
as a layer. `backgroundReach` in `Sources/SwiftUI/SystemParts.swift` decides how far a background reaches.

Not probed: a landscape picture of any of these. Pictures of a grouped and a plain list in both landscape orientations and both styles, alone,
pushed, in a tab and in a sheet, over a presenter of another color, would settle the reach and the sheet's edges.

## Cells

Which rows of a list or a form have public backing views. `Tests/SwipeApp/recorded-trees.json` is the drag recording of
`harness/scenario-swipe`: a form of a slider and 18 rows in a sheet. `ScrollingList` below means the goldens
`scroll_static_rows`, `scroll_rows`, `scroll_header` and `insertion_front`.

The `cells_*` probes record the row views and their window frames, hidden or not, for 30 rows chosen by a condition (every
fifth a button), all 44 points high or cycling through 20, 60 and 100: a list and a form that fill the window
(`cells_list_window`, `cells_form_window`), stand lower and shorter in a `VStack` (`cells_list_stack`, `cells_form_stack`),
in a sheet, filling it and under views 44 and 100 points high (`cells_list_sheet`, `cells_form_sheet`), on a pushed page and
in a tab (`cells_pushed_page`, `cells_tab_page`), and across insertions and removals above and below the bounds
(`cells_list_row_changes`, `cells_form_row_changes`). Each also records the vertical indicator's frame.

- At rest only rows that reach into the list's bounds have cells: at launch the form has the slider's cell and those of
  rows 0 to 9, the last one at y 846.33, and none for rows 10 to 17. The `initialTree` of `ScrollingList` agrees. The
  target therefore gives no cell to a row that has not been in sight, also when its view was built with the list (a row
  under an `if`, or a view of the app's own that the list cannot defer).
- A cell that has been made stays while its row does, also out of sight (steps `up` and `end`; `ScrollingList` after a
  scroll).
- A cell outside the list's bounds is hidden, after a finger's drag (`SwipeApp`, steps `up`, `end`, `back`) as after
  `setContentOffset` (every scrolled snapshot of `ScrollingList`; `cells_*_row_changes`). So is a cell whose row was not
  laid out this time, also where its old frame is inside the bounds: the row an insertion above pushes out keeps a cell at
  y 825, hidden (`cells_list_row_changes`, `oneInsertedAbove`).
- When rows come or go above the viewport, the content offset changes so that the first row whose middle is inside the
  bounds keeps its index, whichever row has that index now. A new row counts 52 points until it is measured. With a row of
  `h` points before that index, one insertion above moves the offset by `52 - h` (`insertion_variable_heights`: -54 and
  -37; `cells_*_row_changes`: -22 with equal rows, 0 where `h` is 52). One removal moves it by the height of the row that
  had the index less the removed row's (`cells_*_row_changes`: 0 with equal rows, -78 for 52 less 130).
- A list in a tab has one more view with subviews in the scroll view, as large as its bounds (`cells_tab_page`), as a
  pushed page's list has its navigation material (`cells_pushed_page`). What the tab's holds is not recorded.
- The rows of a list under other views in a stack are built as they come into sight, as those of a list alone are. A
  recording of `Tests/ListCellsApp` as it stood when it scrolled such a list by buttons had `onAppear` for rows 0 to 14 of
  48 at launch.
- `Tests/ListCellsApp/recorded-trees.json` drags a list of 48 rows that fills the window, 874 points high. After every drag
  the cells are one run of rows without a gap, hidden where out of the bounds.
- A finger's drag has cells made ahead of it, three quarters of the list's height beyond the bounds: rows 17 to 29 after
  the first drag (`nudge-up`), 13 rows beyond the last visible one going on (`up-1`) and 13 before the first going back
  (`down-1`). `SwipeApp`'s form of 591.67 points agrees (`up`). After a jump by `setContentOffset` there are none
  (`scroll_rows`, `step0Tree`).
- From `up-1` on the recording has 35 cells: the rows farthest behind are no longer cells of their own.

## The vertical indicator in bars and after turns (M14)

Twelve public probes ask where the indicator of rows that overflow stands. Each uses 30 and 100 rows of fixed height
50 and records, for the scroll view that overflows, the indicator frames (its subviews 3 points wide, in its own
coordinates), content offset, adjusted and safe-area insets, window frame, bounds and content size: at rest, at a
middle offset and at the end, unless the table says otherwise.

| Probe | Screen |
|---|---|
| `indicator_bare` | a list as the window's root |
| `indicator_navigation` | in a `NavigationStack` with a large and with an inline title |
| `indicator_tab` | in a `TabView` without a navigation bar |
| `indicator_navigation_tab` | in a `NavigationStack` with a title inside a `TabView` |
| `indicator_tab_margin` | in a `TabView` with a top margin of the scroll content of 24 and 60 |
| `indicator_tab_inset` | in a `TabView` with a top `safeAreaInset` of height 40 and 100 |
| `indicator_tab_margin_inset` | both, at each pair of those values |
| `indicator_landscape` | turned to landscape right: alone, and under a navigation bar and a tab bar |
| `indicator_turn_back` | at rest upright, turned and upright again: with margin 24 and inset 40 in a `TabView`, and in a `NavigationStack` |
| `indicator_turning_cover` | behind and in a `fullScreenCover` that turns the screen; the list behind before, while covered (at rest) and after |
| `indicator_form` | a `Form` under no bar, a navigation bar, a tab bar and both |
| `indicator_scroll_view` | a `ScrollView` under the same, and turned and back for no bar and both bars |

What they record, for `List`, `Form` and `ScrollView` alike:

- The indicator is 3 wide and ends 3 from the window's edge, also in landscape (x 868 of 874).
- Its track is the view's height less 6 and less a clearance at each end. At the top that is the adjusted inset with a large title collapsed
  (116, also while the title is expanded and the inset is 168); at the bottom the adjusted inset. The target
  measures the 62-point upper corner clearance from the top of the window and subtracts the distance to the
  scroll viewport. A sheet that starts below this region keeps its own adjusted top inset.
- Its length is that track times the view's height over the content plus the adjusted insets, at least 36 (the UIScrollView memo, S23), and
  its place is the offset's share of the scrollable extent. A list that has not scrolled keeps 7 points at the track's end.
- A list takes the frame when the offset or an inset changes, with the content as it stands then. After a turn that widens the list that is
  the content from before the turn when there is no navigation title over a tab bar. Under both bars the recorded
  length instead fits the content after the turn (the 30-row case of `indicator_landscape` and the app's Form).
  After a turn that narrows the list the estimate of 52 per row fits better than the measured content
  (`indicator_turn_back`).
- A large title that a turn to landscape made inline stays collapsed after the turn back: the top inset is 116 and the offset at rest -116.
- A scrolled large-title list reports 116 in `adjustedContentInset` once the title has collapsed.
- A list at its top stays there across a turn.
- A tab view's bottom safe area over a compact height is 64, five less than the bar's 49 over the inset of 20 would give.
- A `requestGeometryUpdate` from the `onAppear` of a `fullScreenCover` did not turn the screen (`indicator_turning_cover`,
  `CoveredOrientation` 1). One recording gives no rule; the target turns ([gaps](../../known-gaps/SwiftUI/List.md#the-indicator-in-bars-and-after-turns-m14)).

The [ListIndicatorApp recording](../../../Tests/ListIndicatorApp/recorded-trees.json) observes the same List with
a 24-point content margin and a 40-point top inset under a tab bar. The frames below are in the scroll view's
coordinates as printed by the fixture.

| Step | List offset y | Adjusted top and bottom | Vertical indicator frame |
|---|---:|---:|---|
| `launch` | −110 | 110, 83 | (396, 671, 3, 7) |
| `turn`, `cover` | −48 | 48, 64 | (868, 17, 3, 63.333) |
| `turn-back`, `close` | −110 | 110, 83 | (396, 3, 3, 328.333) |

List content stays 1604 points high in both orientations. The track formula above predicts both updated frames
from that content height, including the top clearance of 62 in landscape. The List behind the cover keeps the
same geometry as when turned without a cover. In this app the cover requests landscape after presentation and
the window turns, and the app returns to portrait after dismissal. The immediate request in
`indicator_turning_cover` records a portrait window.

The cover's own scroll view reports bounds 874 × 371, offset (0, 0), bottom inset 20 and content 750 × 668 in
landscape. Its indicator is (868, 39.667, 3, 143.667). The Form under navigation and tab bars records
(868, 3, 3, 58) in landscape with content height 1615 and insets 78 and 64. Back in portrait, the title stays
collapsed and the Form records (396, 3, 3, 328.667) with content height 1580 and insets 116 and 83.
The ScrollView tab records (868, 65, 3, 77.333) in landscape with content height 1338, offset (0, 0), top inset
zero and bottom inset 64. Its frame agrees with the track formula using the reported geometry.

Each probe that turns the screen leaves it upright. The indicator's opacity, which fades by time, is not recorded.
With variable-height rows, `indicator_tab_margin_inset_variable_rows` records
the same resting indicator for both measured content margins and row counts.
`indicator_variable_rows_turn_back` records a 7-point thumb before the turn,
an 83-point thumb turned, and a 515-point thumb after returning to portrait.
The 17-row list reports content heights of 1186⅓ before the turn, 1233⅓ in landscape and 1265⅓
at the first upright sample and at rest.
Three probes record which row heights are there around such a turn: `indicator_turn_back_row_heights` (17 rows,
top margin 16, inset 52), `indicator_turn_back_row_heights_margin` (23, 37, 52) and
`indicator_turn_back_row_heights_long` (93, 16, 100; first recorded with 41). They sample before the turn, turned, at the first pass of the
run loop that finds the indicator placed for the upright screen (without asking for a layout) and at rest. Each
sample holds the content size, adjusted insets, indicator, visible cell frames, and the rows whose bodies were
evaluated or whose content was laid out since the sample before, with the content heights. A last pass scrolls
through the list and records content heights and the final content size. The long probe now has no such pass.
Instead, to tell the indicator's track from the content extent, it scrolls to the bottom and top offsets after the
first upright sample and again after the sample at rest, and records the indicator, `verticalScrollIndicatorInsets`
and the scroll view's geometry at each, so its sample at rest follows the first of these scrolls. Both long
recordings show that the landscape turn has built rows through index 12 and that returning to portrait builds
no additional rows before the first scroll.
Row 11's text is laid out at 15 points in landscape and 30 in portrait even though it is outside the
visible cell set. The retained cells include text rows that shrink from 60 to 52 points in landscape.
The 23-row and 41-row recordings gain 47 points of content on turning and a further 32 on returning, as does
the 17-row and 93-row lists. The 23-row list also gains a visible backing for row 9 in landscape, where its new origin
is within the old viewport end.

In the 93-row `indicator_turn_back_row_heights_long` recording, the portrait bounds are 874 points high
and the adjusted insets are 170 and 83 points. The thumb starts three points from the top of the viewport at
the top offset. At both bottom-offset samples its bottom is at viewport y = 788, three points above the
83-point inset. The reported `verticalScrollIndicatorInsets` are zero on both excursions. The effective
track is 615 points. At the first upright sample the 105-point thumb agrees with the rounded track formula
using the 4872-point estimated content extent, including the top and bottom margins. The reported extent at
that sample is already 5217⅓ points. The first bottom thumb is 98⅓ points, which agrees with the extent
before scrolling even though scrolling lays out more rows and increases the extent to 5545. The first top
thumb and the second bottom thumb are both 92⅔ points, consistent with 5545. After the second scroll to the
top, the 91⅓-point thumb is consistent with the new extent of 5632. These observations support the existing
rule that the indicator uses the content extent available when its frame is calculated.
The backing List exposes the explicit vertical indicator insets separately from the safe area and the
SwiftUI indicator margins, as the zero insets alongside the 615-point track demonstrate. Writing nonzero
values on a List backing and changing them during a turn are not probed. The target uses the same explicit
edge adjustments as the SwiftUI ScrollView backing.

The target measures previously measured rows again when the width changes, using the new row width
even for rows outside the viewport. On the compact turn, an unmeasured row beyond the viewport can
still be measured by the turn prefetch. Rows outside that range keep the ordinary unmeasured estimate.
The fractional frames are consistent with dividing the padded row height by the screen pixel length,
rounding up, and converting back to points. In particular a content height reported as 57⅓ points
has an 87⅔-point backing with 15-point insets above and below.

Not probed: a landscape left, a bottom inset together with these, a turn made while a list is scrolled,
and a width change without an orientation change in a list with several already measured offscreen rows.

## The window tree under a cover and turns (M14)

In `cover_turn_tree`, presenting `fullScreenCover(isPresented:onDismiss:content:)` over a portrait `TabView` with a `List`
leaves the recorded public descendants in the same order, with the same frames, alpha and hidden flags. The cover
remains presented across both turns. The recorded tab bar spans (0, 338, 874, 64) in landscape and returns to
(0, 791, 402, 83) in portrait. The list indicator starts at (396, 781, 3, 7), becomes (868, 65, 3, 55⅓)
in landscape, and becomes (396, 65, 3, 359) on returning to portrait. Dismissal leaves that last frame
in place. At every checkpoint the indicator has alpha zero and its hidden flag is false.

`indicator_turn_without_cover`, `indicator_cover_dismissed_turned` and `indicator_cover_restored_first` take that sequence
apart for a `List` in a `TabView` at its resting offset, with 30 rows of 50 points and with rows of 20, 60 and 100 points:
the turns with no cover, a cover dismissed while in landscape, and a cover dismissed after portrait is restored. At each step
they read the scroll view's bounds, content size, offset and adjusted insets, the frames of the rows that are there and the
indicator's frame.

For both row sequences, the scroll view remains in the window under the cover. Presenting or dismissing the cover
leaves the scroll and row measurements unchanged at the same orientation. In all three recordings the content
height grows on turning to landscape and is retained on return
to portrait. It grows from 1895 to 2007 points with fixed rows and from 1963 to 2079 with mixed rows. The
reported row frames keep their vertical positions and heights across the turns. Rows from the portrait viewport
remain in the reported landscape tree at the new row width, including rows that extend past the bottom of the
landscape viewport. The landscape indicator is
55⅓ points high with fixed rows and 53⅔ with mixed rows. On return to portrait both indicators are 359 points
high at y 3 in the scroll view's coordinates. The recorded row frames do not account for the content-height growth.

The target keeps these backings during the compact layout until the list scrolls or the layout returns to
regular height.

Not probed: the same three sequences with the list already scrolled, or with the taller rows moved to different
positions offscreen while keeping the initial visible rows identical.

`offscreen_rows_measured_in_turn` shows a `List` in a `TabView` whose first 18 rows are 50 points and whose last 12 differ:
rising heights, the same falling, and all 140 points. Through a cover, a turn to landscape under it, the dismissal and the
turn back it reads, at each step, which rows had their body evaluated and which appeared since the step before, with the
content size, offset, bounds and indicator frame. For all three height orders, the simulator builds and shows the
first ten rows in portrait. It evaluates the bodies of the next four during the turn to landscape without calling
their appearance handlers. Neither dismissal nor the turn back evaluates more row bodies in these recordings.
The content height grows from 1895 to 2007 points on the landscape turn and stays there after returning to portrait.

The target estimates the prefetch extent from the previous viewport end plus half the new viewport height.
When the top safe-area accessory exceeds the bottom exclusion in the compact layout, the excess also
contributes to the measurement band. The long variable-row recording, which has the larger top accessory,
then reaches the same last measured row as the two shorter recordings.
It uses estimated row positions to decide which rows to measure, so a taller measured row does not shorten the
prefetch. It stores the resulting sizes without appearing the extra rows. `indicator_turn_back` records a
52-point inset reduction under the collapsed title and a portrait content height consistent with one additional
80-point row replacing a 52-point estimate. The recordings establish the extra measurements in these
configurations but do not determine the exact prefetch extent.

`indicator_grown_under_cover` compares a `List` in a `TabView` that has 5 rows at launch and gets 30 while a cover is over it
with one that has 30 from launch. The screen is turned to landscape under the cover, the cover dismissed and portrait
restored; each step reads the scroll view's content size, bounds, adjusted insets, offset and indicator frame.
The list that starts with five rows grows from 455 to 1895 points in content height under the cover. Its
indicator stays seven points high on the portrait track. From that checkpoint onward its recorded values
agree with the list that started with 30 rows. Both turn to landscape with a content height of 2007 points
and a 55⅓-point indicator, then return to portrait with a 359-point indicator and the same content height.
