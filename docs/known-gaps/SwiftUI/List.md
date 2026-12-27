<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/List

The behavior this area covers is in [the memo](../../spec/SwiftUI/List.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used. Pages read 2026-12-20: those in the memo's table, under
https://developer.apple.com/documentation/swiftui, whose topic lists name the rest.

Footers, row insets, background and separators, the other styles, `onDelete` and `onMove` are since declared by
[ListStyling](ListStyling.md), which supersedes what is said of them below.

## Left out by the item's goal

- Selection: the `List` initializers with `selection:`, `selectionDisabled(_:)`, the look of a selected row.
- Editing: the initializers with `editActions:` and those from a `Binding` to a collection, `EditActions`, `EditMode`, `EditButton`, `moveDisabled(_:)`, `deleteDisabled(_:)`, and
  `onDelete`, `onMove`, `onInsert` and the other members of `DynamicViewContent`; `ForEach` does not conform to that protocol on the target.
- Swipe actions: `swipeActions(edge:allowsFullSwipe:content:)`.
- Refreshing: `View.refreshable(action:)` (declared) as a gesture, `EnvironmentValues.refresh`, `RefreshAction`.
- Other styles: `.inset`, `.sidebar`, `.automatic` with `DefaultListStyle`, and those of other platforms, with their types. The default style, which is also `.insetGrouped`, is reached by setting no style.
  `ListStyle` has no public requirement, so an app's own type can conform to it on the target.

## Not named by the goal

- Hierarchical lists: the initializers with `children:`, `OutlineGroup`, `DisclosureGroup`.
- `Section` with a footer: `init(content:footer:)`, `init(content:header:footer:)`, `init(footer:content:)`, `init(header:footer:content:)`.
- `Section` that collapses: `init(_:isExpanded:content:)`, `init(isExpanded:content:header:)`, `collapsible(_:)`.
- `Section` with a `LocalizedStringResource` as title, with table rows, and inside `Picker` or `Form`.
- Row and section settings: `listRowInsets`, `listRowSpacing`, `listSectionSpacing`, `listSectionMargins`, `listRowBackground`, `listRowSeparator` and `listSectionSeparator` with their tints, `listItemTint`,
  `headerProminence`, `badge`, the section index, hover effects; `defaultMinListRowHeight` and `defaultMinListHeaderHeight` in the environment.
- The look and the touch region of a `Button` or a `NavigationLink` in a row, other than the disclosure mark.
- Open, not verified against the oracle: the mark of a link used as a section's header, and of a link holding a `Text` beside other content; the
  mark's color in a disabled row under the dark style.
- Open, on the target only, cause not examined: after a tap on a value link in a row of a `List` in a `NavigationStack` without a path, an injected
  tap on the back button did not pop the pushed view in a unit program.
- `ScrollViewReader` and the scroll modifiers applied to a list.
- `UICollectionView` and `UITableView`: the recorded tree shows no node of either class by its public name, and the target does not declare them. An app that casts the container to one of them does not build.

The entries of `List`, `Section` and `ListStyle` are under `SwiftUI/ListType`, `SwiftUI/Section` and `SwiftUI/ListStyle`, which are not target areas, with `membersTranscribed` false. What is missing
stays so until these areas are queued.

## Section header text and styles (M14)

The behavior is in [the memo](../../spec/SwiftUI/List.md#section-header-text-m14).

- The eight `SwiftUI/SystemFont/list_header_*` probes fail on the target on widths, glyph boxes and glyph extents only; every color sample agrees. The replacement font's semibold is its bold face
  (`HILL Upland` is 100 points wide in a header against 97.333).
- The width of a header's text differs by the advance widths of the replacement font, whose semibold is its bold face: `list_section_titles` records 94 points for the `Text` header and the target
  gives 95.333.
- A plain list's header does not stay at the top while its section scrolls on the target (S7 records that the header leaves the visible set; a pinned header is not probed).
- A foreground style reaches SwiftUI's text and unpainted shapes only; text fields, controls, bar titles and bar buttons keep their own colors.
- The system's parts under a dark style are not observed ([Appearance](Appearance.md#the-dark-style)). The scroll indicator, invisible at rest, keeps
  its light value.
- Open, not verified against the oracle (the probe set is closed): the values of `.blue`, `.brown`, `.cyan`, `.gray`, `.green`, `.indigo`, `.mint`, `.orange`, `.pink`, `.purple`, `.teal` and `.yellow`, and
  the drawing of the `Font.Weight` members `ultraLight`, `thin`, `medium`, `heavy` and `black`. All are declared and trap.

## Not verified against the oracle

- Scrolling by a finger: no probe can deliver a touch in the oracle's host app ([TouchEvents](../../spec/UIKit/TouchEvents.md)). Probes scroll by `setContentOffset`.
- The frames during an animated insertion, removal or move. Probes record the state at rest.

## Drawing

- The corner is a curve fitted to rows 370 wide and 52 to 130 high ([memo](../../spec/SwiftUI/List.md#the-section-cards-corners)). Rows
  between 74 and 120 high or outside those heights, a list narrower than two corners and the dark appearance are not observed.
- The area's public probes that still fail are `scroll_generated_headers`, `scroll_round_trips`, `scroll_rows` and `scroll_static_rows`,
  and the three [below](#the-indicator-in-bars-and-after-turns-m14).
- `card_corner_row_heights` spends most of its time drawing the window offscreen at three pixels a point, so its margin to the probe time
  limit of 10 seconds depends on the machine's load. It passes by itself at a load of about 57.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:3068: Whether content of a default-style List row that reaches past the row's top or bottom edge into a neighbouring row of the same section is cut there; the target cuts it.

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a row whose height follows its own measured frame, data that grow when the last row appears.
- Non-finite and degenerate input: two elements with one id, a range with a changing count in `List(_:rowContent:)` for a range, rows of zero, negative or infinite height, a list in a frame of zero size.

## Remaining public probes after the second review

The target build succeeded without errors or warnings. The final public List judge reported 58/62 PASS. The four remaining failures concern the backing views retained or reused after scrolling. The body counts, frame preferences, and scroll geometry agree in all four. No List probe was on the passing list before this item.

| Public probe | Oracle and target result |
|---|---|
| `scroll_generated_headers` | After returning to the initial offset, the oracle's first retained public backing has global y = 186 and height 74. The target retains the prefetched backing at y = 880.666667 and height 52. The initial and outward snapshots agree. |
| `scroll_round_trips` | The short excursion and return agree. The oracle's later snapshots are consistent with reuse of previously mounted backing views, while the target keeps the individually cached backing frames and reattaches visible identities. The judge reports unequal public UIView sequences in steps 2 through 5. |
| `scroll_rows` | After returning to the start the oracle retains a backing at global y = 245 alongside the newly attached rows. The target retains the unused backing at y = 911. |
| `scroll_static_rows` | After returning to the start the oracle retains the backing at y = 837 at the front of its sequence, followed by the distant rows and the reattached initial rows. The target starts the sequence at y = 1015. |

The probes remain public and unskipped. Exact reuse order and the selection of unused backing views remain open in the closed review set. The target retains measured row heights and row-local state separately from the backing views; an unmeasured row starts with a 52-point height estimate.

The longer removal and conditional-section probes, which had failed in the first run, now pass. The target retains the removed backing for possible reuse and the evaluated conditional section while it is absent. State after the reinsertion of a conditional section was not recorded.

The variable-height insertion probe agrees by the rule of [Cells](../../spec/SwiftUI/List.md#cells) for rows that come or go above the viewport. The long static list and collection-generated headers now defer body evaluation and the multiline Text row and header-font environment probes agree.

The negative non-View Section builder diagnostic and translation of a Section title literal in the main bundle remain open, as documented in the memo.

The accompanying `SwiftUI/SystemFont/list_section_titles` probe also remains failing. The explicit Text header width is 94 points on the oracle and 91.333333 on the target. The difference is recorded in [the SystemFont gaps](SystemFont.md).

## Cells beyond the screen (M14)

The rules that are followed are in [the memo](../../spec/SwiftUI/List.md#cells). This supersedes "The cells an app's form
keeps" as far as it speaks of the launch.

- `cells_tab_page` stays failing. In a tab the simulator has one more view with subviews in the list's scroll view, at
  (0, 0, 402, 874): 12 such views against the target's 11 with rows of 44 points, and 10 against 9 with several heights.
  The rows' cells agree. No recording shows what the view holds, so the target does not add it; a tree recording of a list
  in a `TabView` would settle it.
- `scroll_generated_headers`, `scroll_round_trips`, `scroll_rows` and `scroll_static_rows` stay failing: which cell is kept
  or used again after a scroll, and in which order (the table above).
- In `Tests/SwipeApp/recorded-trees.json` the form's cells, hidden and shown, agree at every step. The form's hidden
  scroll indicator, 3 by 7 points at x 396, is at y 808 on the simulator and at y 830 on the target at launch.
  `cells_form_sheet` records 830 for a form under views 44 and 100 points high; what moves it under a text and two
  horizontal scroll views is not recorded.
- The order of the cells among the list's views differs after a drag: in that recording from `end` on, where the simulator
  lists the hidden rows 6 down to 0 and the slider after row 17. No rule for it follows.
- How many cells a long list holds. In `Tests/ListCellsApp/recorded-trees.json`, 48 rows of 52 points in a window 874
  high, the simulator has 35 cells from `up-1` on and the target keeps every row it has made one for. One recording of one
  height gives the number, so no rule for it follows; drags of lists of two other heights and row heights would settle it.

  | Step | Offsets, simulator and target | Cells | Rows the target has beside the simulator's |
  |---|---|---|---|
  | `up-1` | 707.33, 738 | 35, 43 | 0–7 (the simulator lacks row 30 the other way, by the offsets) |
  | `up-2` | 1388.67, 1438 | 35, 48 | 0–12 |
  | `end`, `nudge-down` | 1711, 1711 and 1622.33, 1611 | 35, 48 | 0–12 |
  | `down-1` | 941.33, 911 | 35, 48 | 0–3 and 39–47, with row 34 by the offsets |
  | `down-2` | 260.33, 211 | 35, 48 | 35–47, with row 21 by the offsets |
  | `top`, `again` | −62, −62 and 26.67, 38 | 35, 48 | 35–47 |

  Up to there (`launch`, `nudge-up`) the cells and their order agree.
- In the same recording the log lines differ after `launch` for reasons of the scroll view: the offsets differ by
  `UIKit/DragDistances`, the simulator bounces past the end and the top, where rows 32 to 34 and 12 to 14 disappear and
  appear again, and it says each row as the finger passes it, while the target draws less often and says several at once.
- Open, not verified against the oracle: the cells after rows are inserted or removed in a list or a form that does not fill
  the window (in a stack, a sheet, a pushed page or a tab), and several rows changed at once or moved above the viewport.
- Open, not verified against the oracle: which cells of a list longer than the pool of cells a finger's drags keep, drop
  and use again. `Tests/ListCellsApp` asks this of 48 rows.

## Collection links in an app root (M14)

The launch comparison after `tools/clone-apps clean-architecture-swiftui` and
`tools/app-scenario clean-architecture-swiftui --steps 0` failed at
`tree[0].children` on the public class sequence. The class sequence diagnostic
is truncated. The `launch` recording has two white row backings, both public
`UIView`, at window frames `[16,168,370,90]` and `[16,258,370,90]`. Its single
inter-row separator is private, at window frame `[48,257,322,1]`. Neither row
has a public `UIImageView` descendant. The `NavigationStack/link_list_row`
golden likewise records two public row backing views and a scroll indicator,
with no row image. These observations do not establish the requested public
separator or disclosure image classes, ordering, or geometry for collection
links. No new public row nodes are inferred from those observations.

The launch recording's 12-point label is at
`tree.children[0].children[0].children[0].children[0].children[0].children[1].children[1].children[0].children[0].children[1]`.
It has nil text, zero height, alpha zero and window frame
`[10,164.666667,382,0]`. It is under the navigation bar's refresh presentation,
which is already modeled by `RefreshIndicatorPresentation`, rather than a
row or separator. The collection-link mounting test checks this status label.

`Text` previously supplied measurement alone. The collection-link mounting
test with a stacked label fails before the repair because neither text paints
pixels. The repaired layout paints shaped font outlines using the same line
layout and configured faces as measurement, in a layer in the row's drawing
container. The actual glyph pixels, typographic colors, separator alignment
for arbitrary label content, and disclosure geometry are not verified against
the oracle by the launch tree or public goldens. In particular a recording of
a collection list with stacked, padded labels at rest, including public class
paths and frames of any disclosure image and separators, would settle the
missing geometry.

The repaired build succeeded with zero errors and warnings. The List public
judge returned 58/62 PASS, with the same four scrolling failures listed above:
`scroll_generated_headers`, `scroll_round_trips`, `scroll_rows`, and
`scroll_static_rows`. None is listed in `conformance/PASSING.txt`. The launch
comparison still reports the public class sequence difference at
`tree[0].children`; painting the text changes layers without adding a UIKit
child, so the remaining tree discrepancy requires evidence of the missing
public nodes.

The corrected build was also used by the Text judge, which reported 52/53
PASS with the previously documented `SwiftUI/Text/height_constraint` failure.
The independent `test_swiftui_first_screen_layout` test passes, including the
two 90-point row backings, placement below the navigation bar, refresh-label
geometry, four nonempty text images, distinct titles and identical captions.

The NavigationStack judge reported 33/81 PASS (48 FAIL), matching the existing
count in [NavigationStack](NavigationStack.md). The public failure names for
that area are listed in [FirstScreenLayout](FirstScreenLayout.md#existing-public-failures).

The M14 probe review confirmed that the launch recording already uses the
requested collection and stacked-label setup. Its public row backings are
leaves, and the separator is recorded as private. The item expressly
excludes adding or changing probes, so a fresh controlled recording of this
behavior would require a separate item. Public separator and disclosure
image classes, order and frames remain unverified against the oracle.
See [the collection-link observations](../../spec/SwiftUI/List.md#collection-links-at-app-launch-m14).

The private inter-row separator has sufficient existing evidence to repair
its leading alignment: the launch frame is consistent with the padded
text's leading edge, and `multiline_text_rows` records different leading
coordinates following text widths. The new mounting regression fails before
the repair at the separator frame assertion. It also checks the default
inset when only colored content follows a spacer. Public separator and
row-image classes remain uncovered, as described above.

The separator-alignment build succeeded with zero errors and warnings. The
mounting test now passes, including the recorded private separator frame,
public backing leaves, absence of public row-image descendants in this
configuration, and the default separator inset for colored content.

After the separator repair the List judge again reported 58/62 PASS, with
only `scroll_generated_headers`, `scroll_round_trips`, `scroll_rows`, and
`scroll_static_rows` failing. The launch comparison again failed at the
truncated `tree[0].children` public class sequence diagnostic. This private
separator geometry repair does not add a public child to that sequence.

### First differing public node at launch

The settled target tree was captured with the normal `nashi build`, `run`
and `tree` requests, using the same fixture directory, locale, fonts and
settling check as `tools/app-scenario`. The comparator hoists the children
of `<private>` nodes to their nearest public ancestor. The following are the
complete effective class sequences below the public window `tree[0]`, before
the session-class repair. The index is zero based.

| Effective indices | Oracle | Target before repair |
| --- | --- | --- |
| 0–13 | `UIView, UIView, UILabel, UIView, UIView, UIImageView, UIView, UIView, UIImageView, UIView, UIView, UILabel, UIView, UIImageView` | same sequence |
| 14 onward | `UISwitch, UISegmentedControl, UISlider, UISwitch, UISwitch` | `UIView, UIView, UIView, UIView, UIImageView, UIImageView, UIImageView, UIView, UIView, UIView, UIView, UIView, UIView, UIView, UIView, UIView, UIView` |

The first differing effective path is `tree[0].children[14]`. The oracle's
`UISwitch`, at raw path
`tree.children[0].children[0].children[0].children[1].children[0]`, has
window frame `[345.666667,727.666667,63,28]`. The target's hoisted `UIView`
at that effective index has the same raw path and window frame
`[345.5,724,63,28]`; its parent at
`tree.children[0].children[0].children[0].children[1]` is reported as
`<private>`. The parent is a real `UISwitch` created by `Toggle` in
`ViewCore.swift`. The actual class is missing because `SessionSnapshot.swift`
recognizes only four public view classes in regular tree responses. This
hoists the switch's public descendants, and likewise those of the slider
and segmented control, into the window's effective child list. The row
backings at effective indices 0 and 1 already match the recorded window
frames exactly.

The independent `test_session_tree_public_form_controls` mounts a switch,
segmented control, slider and a private switch subclass in its own window.
Before the repair it reports four `<private>` classes. The repaired session
serializer names the exact three documented public form-control classes
while retaining private subclass classification and the original hierarchy.

After the class repair the build succeeded with zero errors and warnings,
and all three `test_session_tree` integration tests passed. A fresh settled
capture has exactly the oracle's 19 effective window children in order,
including all five form controls at indices 14–18. Both row backings still
match the oracle's window frames. The target private separator at raw path
`tree.children[0].children[0].children[0].children[0].children[0].children[0].children[0].children[3]`
has frame `[48,89,322,1]` and window frame `[48,257,322,1]`, matching the
oracle. The nil-text, 12-point refresh status label at target raw path
`tree.children[0].children[0].children[0].children[0].children[1].children[0].children[0].children[0].children[1]`
has window frame `[10,164.666667,382,0]` and alpha zero, also matching the
recording to its precision.

The actual app-scenario rerun now reports a different first failure:
`tree[0].children[2] UILabel: key "accessibility" is missing`. This is the
scrolling navigation title, outside the row content. The following additional
launch differences are visible after the class sequence matches. Paths in
the first column use the comparator's effective public child indices.

| Effective path | Oracle | Target |
| --- | --- | --- |
| `tree[0].children[2]` | Large title accessibility label `Countries`, traits 65536, frame `[16,119.666667,155.333333,40.666667]`; local frame y = 3.666667; layer width 155.333333 | Accessibility omitted; local frame y = -48.333333; layer width 159 |
| `tree[0].children[5]` | Upper navigation material image at `[-120,-166,642,332]`, visible, alpha 0.01 | Zero frame and bounds, hidden, alpha 0 |
| `tree[0].children[11]` | Inline title accessibility label `Countries`, traits 65536, frame `[162,88.666667,77.666667,20.666667]`; layer width 77.666667 | Accessibility omitted; layer width 79.666667 |
| `tree[0].children[13]` | Search image bounds `[0,0,20.333333,18.666667]` | Bounds `[0,0,20.666667,19.333333]` |
| `tree[0].children[14]` | Switch window frame `[345.666667,727.666667,63,28]` | `[345.5,724,63,28]` |
| `tree[0].children[15]` | Segmented control window frame `[376,760.333333,10,32]` | `[376.166667,760,30.333333,32]` |
| `tree[0].children[16]` | Slider window frame `[376,798.666667,10,31]` | `[376.166667,799,30.333333,31]` |
| `tree[0].children[17]` | Switch window frame `[345.666667,837.333333,63,28]` | `[345.5,838,63,28]` |
| `tree[0].children[18]` | Switch window frame `[345.666667,873.333333,63,28]` | `[345.5,874,63,28]` |

These navigation-title, edge-effect, search and overlay-control differences
are separate from the now-matching row backings, separator and refresh-label
placement. The app comparison is still failing; the original class-sequence
difference is resolved.

The overlay controls, effective indices 14–18, now have the recorded x coordinates and widths. Their y coordinates are unchanged from the
table; see [the FormControls gaps](FormControls.md#open-first-screen-overlay-geometry).

### Navigation bar and search field at launch

A later capture of the `launch` step (M14) agrees with the recording on two of the table's geometries. The large title's label has y 3.666667
in its superview and y 119.666667 in the window, and the upper material image is visible with frame `[-120,-166,642,332]` and alpha 0.01. The
search image still differs: its bounds are 20.666667 by 19.333333 against the recorded 20.333333 by 18.666667. The goldens give the smaller
size to a field whose toolbar button appears after it; on the target this app's button is there before the list, and the order in which iOS
delivers the app's permission state and its loaded data is not settled by any source
([observations](../../spec/SwiftUI/SearchableField.md#the-magnifier-of-a-field-that-arrives-late)).

The `accessibility` entries are still missing. The large title's label is 159 points wide against 155.333333 and the inline title's 79.666667
against 77.666667, which come from the substitute font.

The goldens record the smaller search image only for a large-title root: a list replacing the content above the presented field, the first
rows of its empty list, or its first toolbar button. In the other cases listed under
[Not probed](../../spec/SwiftUI/SearchableField.md#not-probed) the target keeps the larger image, and what iOS shows is open: an inline-title
or pushed screen, rows or a button that disappear and come back, several buttons arriving at once, a push under a shared field, and rows or
content that change while the screen is covered. The overlay controls are not affected by this repair; their state is given above.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2612: The default font and color of Text in a sheet presented from a view inside a List section header.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2612: The font and color of the label of a Button in a List section header.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:1822: A hosting controller's view whose backgroundColor the app sets to UIColor.white, in a window whose overrideUserInterfaceStyle is dark.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:4781: The background of a sheet and the colors of its Text and unpainted shapes when the presenting view has a dark color scheme set in the environment.

## The indicator of rows that fit

Item `UIKit/HiddenIndicatorLength` (memo `docs/spec/UIKit/UIScrollView.md`, S31). Item `SwiftUI/ListQuarantined` judged the
public `SwiftUI/List` probes at 69/76 with two quarantined. `indicator_sheet`, which then waited for
`navigationBarTitleDisplayMode(.large)`, passes since.

### The second scroll view of a presented search

`indicator_search` was quarantined after it came to describe the scroll views after the first. It is discarded (ADR-0075)
and asked again in five probes, one record family each. Three have goldens and pass:
`searchable_indicator_presented_state` (two scroll views while the search is presented),
`searchable_second_scroll_class` (the second one and its superview are of private classes) and
`searchable_second_scroll_visibility` (not hidden, alpha 1).

`SwiftUI/List/searchable_second_scroll_frame` (window frame and bounds) and
`SwiftUI/List/searchable_second_scroll_content` (content size) stay quarantined (§7.2), and the oracle is not asked
again. Both record that second view, a private one, which the target takes to be the view that holds the insertion
point and selection ends of the presented search; that the simulator's view is the same one is not established. The
oracle's three runs did not agree on either probe, so neither has a golden; the quarantine lines do not say which record
varied or why. No app can depend on these values: no public API hands out this view or promises that it exists, and the
probes come by it only by walking the subviews of the hosting view and casting to `UIScrollView`. The target's place in
the hierarchy, frame, bounds and content size for it are not verified against the oracle.

A touch in a list whose rows fit gives its indicator a new frame (`Tests/HiddenIndicatorApp/recorded-trees.json`,
step `touch`). The same recording shows 24 points in step `push`, right after the list is pushed; the target keeps 7
there until a touch.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2586: The vertical indicator frame of a List at rest after its bottom safe area or keyboard inset changes while its rows overflow, and after its rows change from overflowing to fitting with the insets unchanged; the target takes a new frame in both cases.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:3085: The vertical indicator frame of a large-title searchable List with its search presented, for rows that fit.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2691: The vertical indicator frame of a List whose rows fit after a touch on its empty area below the rows, and after a touch on a control inside a row, such as a Toggle or a TextField.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2812: The vertical indicator frame of a searchable List whose rows fit, with its search not presented, after a touch on the list or a change of its content offset.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:3380: The pixels of a Rectangle filled with .red or Color.red.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/SwiftUI.swift`:974: The color of a Text with foregroundStyle(.primary) inside a view with foregroundStyle(.secondary).
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/List.md`:339: The position and side insets of the separator that closes the last row of a section in a plain List; no golden in the tree records it.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:4533: The width of a `NavigationLink` in a `List` row beside a `Spacer` or another width-flexible view in an `HStack`, with a label of fixed width.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewCore.swift`:2975: The ground and row background colors of a `List` with `listStyle(.grouped)` in the dark style.
- Review finding open, not verified against the oracle: `docs/spec/SwiftUI/List.md`:398: The background of a List in landscape left and right, in the light and dark styles, alone, in a NavigationStack, on a pushed screen, in a tab and in a sheet: its reach past the side safe-area insets, and where it ends at a sheet's edges, is not compared with a recording.
- The Reader app scenario recorded scroll edge-effect views at the bottom of a `List` under a tab bar that were missing at the time. The shared tab-bar edge effect now supplies that geometry, as described in the [TabView memo](../../spec/SwiftUI/TabView.md#the-bar-in-an-apps-window-tree).
  It also recorded the landscape indicator at the window edge and 10 points below the target's inset indicator, with placement and
  length differences after turning back to portrait. The recorded thumb after the return was 1.33 points longer on iOS.
  See [the indicator findings below](#the-indicator-in-bars-and-after-turns-m14) for the later comparisons. Window-tree comparisons
  of lists under a tab bar, under other bars and without a bar, in both orientations and at several content heights, would clarify
  when the List's edge-effect views appear. They would read the views at the bottom edge and the vertical indicator's frame, and
  after a turn to landscape and back the indicator's frame and the content offset, with the list not scrolled beforehand.
  The goal of `HumanApp/Reader` names and counts no probe, so that item added none for these.

## The cells an app's form keeps

`SwiftUI/ListCells`. What is left of the difference is under [Cells beyond the screen](#cells-beyond-the-screen-m14).

## The indicator in bars and after turns (M14)

- `cover_turn_tree` remains failing on the compact tab bar's item frames. In landscape the first image starts at
  (359, 349⅓) on iOS and (361, 349⅔) on the target. The selected view starts at x 353 versus 355 and is 73⅓
  versus 71⅔ points wide. The Reader item retains main's tab-bar layout. A compact tree recording that varies
  title lengths independently of symbol widths would help separate text measurement from item padding and alignment.

Item `SwiftUI/ListIndicator` ([memo](../../spec/SwiftUI/List.md#the-vertical-indicator-in-bars-and-after-turns-m14)). Three of its probes stay
failing. Their resting indicators agree except where said.

| Public probe | Oracle and target |
|---|---|
| `indicator_turn_back` | After returning to portrait under a title, iOS reports a content height of 1944 points with 30 rows and 5584 with 100 rows. The target reports 1916 and 5556. The difference is consistent with one more measured row. Row identities and extents immediately before and after the inset change would distinguish measurement during the orientation change from measurement after the title collapses. |
| `indicator_landscape` | Initial content height for the bare 30-row list now agrees. At the middle and end offsets the oracle heights are 2063 and 2231, against 2035 and 2203 on the target. The end indicator is also positioned and sized differently. Under navigation and tab bars the resting indicator is 48⅔ points long on iOS and 51⅔ on the target. |
| `indicator_turning_cover` | The simulator did not turn for the request from the cover's `onAppear`, and the target turns, so what is recorded while covered and after differs. |

For the titled return, extending the compact prefetch band by the restored viewport's extra reach and translating
the band by the measured growth and the change in the first row's origin still gave 1916 and 5556 in the public
judge. Selecting new rows in updated rather than prior estimated positions was also tried on the compact turn.
It measured one extra row in the 17-row variable list and left its restored extent eight points too tall.

`offscreen_rows_measured_in_turn`, `indicator_turn_without_cover`, `indicator_cover_dismissed_turned` and
`indicator_cover_restored_first` pass with the prefetch rule in the [List memo](../../spec/SwiftUI/List.md#the-vertical-indicator-in-bars-and-after-turns-m14).
The first probe sees row body evaluations and appearances. It does not see size proposals themselves, which
would require a layout or representable API the target does not declare. Varying the pre-turn offset and viewport
height would help distinguish the exact prefetch extent and clarify the remaining content-size differences.
Comparing an orientation request in `onAppear` with one from a button, in covers and sheets with and without
animation, could explain the separate orientation gap.

`indicator_grown_under_cover` passes. Starting with a fitting list and adding rows under the cover leaves the
same post-turn indicator as starting with overflowing content. This case does not reproduce the Reader's
remaining indicator height difference.

The app's delayed request does turn the cover, and the target session matches the indicator of the List behind it
and after dismissal. The cover's own ScrollView thumb is at window y 70.667 and is 143.667 points long in
`Tests/ListIndicatorApp/recorded-trees.json` (step `cover`). The target leaves the scroll offset unchanged and
recomputes the thumb using the screen clearance remaining below the ScrollView's top. It gives y 64.976 and
length 146.667. The recording does not establish how that clearance changes with the position of the ScrollView
inside the cover. Measurements at multiple vertical positions, with content that fits before the turn and content
that already overflows, would distinguish screen clearance from a track carried over from the portrait layout.

The same session drives the Form and ScrollView tabs. At `form-turn` the target reports a thumb 59.333 points
long, against 58 on iOS, with the same window position (868, 81) and width of 3. The Form uses the shared
track formula, but the recorded length uses a newly measured content height of 1615 points. Row frames and
content size immediately after the turn, before and after offscreen rows are measured, would distinguish the
measurement order. The target agrees at `form`, `form-back`, `scroll` and `scroll-turn`. The session checks
the Form's track placement in landscape and leaves that length open.

Not verified against the oracle: a turn made while a list is scrolled, landscape left, a horizontal or two-axis `ScrollView` in landscape
(its sides are as before), and a launch in landscape.

The resting indicator 808 and 918 down that `Tests/SwipeApp` and `Tests/ControlsInRowsApp` record
([FormParts](FormParts.md#controls-in-rows)) is still unexplained.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/Lists.swift`:545: The vertical indicator of a List with rows taller than 52 points after its width changes without a turn of the screen (for example when a sibling view or a horizontal padding changes); the target takes it as a turn and, when narrowing, computes it from 52-point rows.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ScrollContainers.swift`:708: The top of the vertical indicator of a ScrollView in landscape that ends short of the screen's trailing edge (for example the leading pane of an HStack): the target keeps 62 points clear there, while a List in the same place keeps none.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Lists.swift`:571: The offset and title of a List under a large title in landscape when rows are removed while its title is collapsed, so that the remaining rows fit: the target returns to the expanded title's resting offset.
- The repaired target was replayed against the existing recordings at steps 5 and 7 of `start` and 8 and 9
  of `reader`. At all four steps the scroll bounds are 402 × 874 with origin (0, −114), and the indicator
  starts at (396, 3) with a width of 3 on both systems. Its height is still 112⅔ points on iOS and 112 on the
  target. The target installs the portrait return thumb using estimated row heights, so correcting measured
  row heights and measuring more offscreen rows do not directly change that denominator. With the same track,
  the two rounded thumb lengths would be consistent with iOS sizing from a roughly 0.6% smaller total extent.
  With the same total extent and a track near 671 points, they would instead be consistent with a track about
  four points longer.
  The walkthrough trees do not record the content extent or indicator track insets at installation, so they cannot
  distinguish a different transient extent from a different bottom track exclusion in those steps. The
  93-row public recording confirms that the established track calculation and estimated return extent can
  produce the iOS thumb together. It records a 105-point thumb at a different top inset and does not reproduce
  the walkthrough discrepancy.

- Disputed probe finding a9bb8b53a64b4a0e. Open, not verified against the oracle for the effective track of a
  mixed-height `List` in a `TabView` with scroll-content margins and a 114-point adjusted top inset. At the
  recorded upright walkthrough steps the oracle thumb is 112⅔ points high and the target thumb is 112 points.
  The 93-row public golden instead records a 105-point first upright thumb with a 170-point adjusted top inset.
  A recording with the 114-point inset and a thumb near 112 points would settle the difference by sampling
  the first portrait thumb installation after the turn and the resting state. At the top and bottom offsets,
  record the scroll bounds, offset, content size, adjusted content inset, explicit vertical indicator insets
  and thumb frame together to distinguish a difference in track length from a difference in the content extent
  used at installation.

### Geometry observations in variable rows

`indicator_turn_back_row_heights`, `indicator_turn_back_row_heights_margin` and
`indicator_turn_back_row_heights_long` also record which `GeometryReader` closures evaluate. In the 17-row
recording, iOS reports 11 row geometry observations on each width change. The target measures offscreen rows
for its extent without rendering their backgrounds and reports five geometry observations on each turn. On the
scroll through every row, the oracle reports four new observations and the target reports fourteen. A recording that
varies row size and position independently would distinguish geometry readers invalidated by width, height or origin
from geometry readers evaluated when the backing is prepared offscreen.

The new `indicator_turn_back_row_heights_long` golden establishes a 615-point effective track in its
93-row screen. Its first upright thumb is 105 points. Both bottom samples end three points above the
adjusted bottom inset. The two scroll excursions also show that thumb length can reflect the extent
before the scroll lays out additional rows. See [the memo](../../spec/SwiftUI/List.md#the-vertical-indicator-in-bars-and-after-turns-m14).

The `indicator_landscape` recordings show the bare 30-row list growing by the height of one more replacement
of an estimated row than the target reports at the middle offset. They do not identify that row. The under-bars
sample also differs on the resting thumb even with the same reported content extent. Row identities and heights on
the first layout at the middle offset and the content extent at initial thumb installation under both bars would
distinguish which geometry is being used in each case.

The original three variable-row recordings agree on the built rows and content extents at the turn and return.
The former 41-row list builds four additional rows and reports 2481⅓ points in landscape and 2513⅓ in portrait.
It reported 12 geometry observations at each width change and 28 on the final scroll through the list, against
4 and 39 on the target. The current 93-row probe replaces the final scroll through the list with two excursions
to the bottom and back. The target matches its indicator and content extent samples. The row geometry
observation counts in landscape, at the first upright sample and at rest are 12, 12 and 19 on iOS against
4, 4 and 11 on the target. In the margin variant the counts are 12, 11 and 10 on iOS against 5, 5 and 20 on the target.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Lists.swift`:877: A `List` first shown in landscape and then scrolled, or given a new content height: whether the vertical indicator stays inside the trailing safe-area inset or moves to the window's edge.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ListStyling.swift`:791: A long `List` moved far down with `ScrollViewProxy.scrollTo` and then turned to landscape: which of the unmeasured rows above the viewport are measured in the turn, and whether the visible rows keep their place.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Lists.swift`:566: A `List` turned to landscape and then, without a scroll, given enough new rows above the rows shown before the turn to push them out of sight: whether and when their `onDisappear` is called.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ListStyling.swift`:804: A `List` whose `listRowInsets` are written outside its `ForEach` or on its `Section`, with rows off screen, after the list's width changes: the content size and indicator, since the rows measured off screen may not take those insets.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Lists.swift`:617: A `List` turned to landscape with a top `safeAreaInset` taller than its bottom inset, other than 100 points over a tab bar (for example 52 points without a tab bar, or 200 points): how many rows beyond the viewport are measured, and so the content size and indicator after the turn and back.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/Lists.swift`:170: Setting a nonzero `verticalScrollIndicatorInsets` on the `UIScrollView` behind a `List`, also before and during a turn of the screen: the indicator's frame and whether the value is kept.
