<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Toolbars

Spec memo for `toolbar` with placements, `ToolbarItemGroup`, several items and `if` in the builder, `toolbar(_:for:)`, `toolbarBackground` and
`navigationBarTitleDisplayMode`. One `ToolbarItem` in the default placement, the bar, titles, the back button, the shape behind the bar's buttons
and its shadow are in [NavigationStack](NavigationStack.md), which this memo builds on. What is left out is in
[the gaps file](../../known-gaps/SwiftUI/Toolbars.md).

## Scope

What must match: frames of bar, items and content, the order of items, the public structure of the window, the accessibility tree, and what a tap
reaches (the last shown on the target alone). The bound is 60 public probes and at most 12 more for [Widths](#widths). How single pixels are drawn is bounded by PROMPT.md §7.6, "Single
pixels in a line of an app". A bar or group of buttons that floats over the content has a soft shadow where it has one on iOS, and no glass
(ADR-0301). A unit test on the picture of a session finds each drawn part, texts among them, at its place.

## Sources

Fetched 2026-12-24, one page a second, as JSON under `https://developer.apple.com/tutorials/data/documentation/swiftui/`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [topics] | S/toolbars |
| [toolbar] [views] | S/view/toolbar(content:), S/view/toolbar(content:)-7vdkx |
| [TIP] | S/toolbaritemplacement |
| [P.name] | S/toolbaritemplacement/name in lower case, one page for each of `automatic` and the members of D5 to D12 |
| [G] [G.init] [G.label] | S/toolbaritemgroup, /init(placement:content:), /init(placement:content:label:) |
| [TCB] | S/toolbarcontentbuilder, the `ToolbarContent` overloads of `buildBlock` (suffixes -1fjnr, -7ansp, -59oav, -61jaj, -5vqsj, -6f1h8, -7t10z, -6pokm, -51l35) and buildif(_:)-8nv4q |
| [TC] | S/toolbarcontent |
| [vis] | S/view/toolbar(_:for:), S/visibility |
| [TP] | S/toolbarplacement, with /automatic, /navigationbar, /tabbar, /bottombar |
| [bg] [bgvis] | S/view/toolbarbackground(_:for:), S/view/toolbarbackground(_:for:)-7lv0f |
| [mode] [TDM] | S/view/navigationbartitledisplaymode(_:), S/navigationbaritem, S/navigationbaritem/titledisplaymode and its three cases |

The pages describe a later SDK than the pinned oracle (iOS 26.2). `toolbar(_:for:)`, `toolbarBackground(_:for:)` with a `Visibility` and the
`navigationBar…` placements are deprecated only from 27.3, so they are current here.

## Documented behavior

### Content

- D1. `toolbar(content:)` takes `ToolbarContent` [toolbar], or views [views]. The pages say items are given either each in a `ToolbarItem` or as a
  `ToolbarItemGroup`; nothing says where plain views go.
- D2. Each view of a `ToolbarItemGroup` gets an item of its own, in the group's placement [G.init]. The default placement is `automatic`.
- D3. The builder takes one to ten expressions and an `if` without `else` [TCB].
- D4. Items that do not fit may go to an overflow menu [TIP]. Outside this area.

### Placements on iOS

- D5. `automatic`: the trailing side of the navigation bar [P.automatic].
- D6. `principal`: the center of the navigation bar, and it takes precedence over the title of `navigationTitle` [P.principal].
- D7. `cancellationAction`: the leading edge of the bar [P.cancellationAction]. `confirmationAction`: the same place as `primaryAction`
  [P.confirmationAction], which is the trailing edge [P.primaryAction].
- D8. `destructiveAction`: the trailing edge [P.destructiveAction].
- D9. `navigation`: the leading edge; in a compact width with a system item such as the back button there, the place of `primaryAction`
  [P.navigation].
- D10. `topBarLeading` and `topBarTrailing`: the two edges of the navigation bar [P.topBarLeading] [P.topBarTrailing]. The deprecated
  `navigationBarLeading` and `navigationBarTrailing` name the same edges [P.navigationBarLeading] [P.navigationBarTrailing].
- D11. `bottomBar`: the bottom toolbar [P.bottomBar]. `status`: the center of the bottom toolbar, for information and not for actions [P.status].
- D12. `keyboard`: above the software keyboard when it is up, at the bottom of the screen with a hardware keyboard [P.keyboard].
  `secondaryAction`: a frequent but not required action; no place is given [P.secondaryAction].

### Visibility and background

- D13. `toolbar(_:for:)` states a preferred visibility for the bars named, several at once; it flows up to the nearest container that draws the
  bar, and may not be met [vis]. A `Visibility` is `automatic`, `visible` or `hidden` [vis].
- D14. The placements of bars are `automatic` (the navigation bar on iOS), `navigationBar`, `tabBar` and `bottomBar` [TP]. A call with no bar is
  `automatic` by the page's example of `.toolbar(.hidden)` [vis].
- D15. `toolbarBackground(_:for:)` states a preferred shape style for the background of the bars, flowing up like D13; inside a tab view it holds
  while the tab is active [bg].
- D16. With a `Visibility` it states whether the background shows. `automatic` makes it depend on where a list or scroll view rests; at the end of
  the content the bar's background is transparent; `visible` keeps it [bgvis].

### Title display mode

- D17. `navigationBarTitleDisplayMode(_:)` sets `automatic`, `inline` (in the bar's standard bounds) or `large` (a large title in an expanded
  bar); `automatic` takes over the mode of the item before [mode] [TDM].

## Recorded by earlier items

The goldens and measurements are cited in [NavigationStack](NavigationStack.md):

- The bar at (0, 62, 402, 54) inline and (0, 62, 402, 106) with a large title on a 402 by 874 screen.
- A text button alone: a shape 44 high at y 62 that ends 16 points from the bar's edge, the content at least 4 inside, one shadow and rim
  ([the shape](NavigationStack.md#the-shape-behind-a-text-button-in-the-bar)).
- Several shown items in the trailing place share one shape.
- A back button: a circle 44 by 44 at (16, 62).
- A sheet's bar is the same bar.

## Declarations

In `Sources/SwiftUI/Toolbars.swift`; layout and drawing in `Sources/SwiftUI/ToolbarLayout.swift`; what a navigation stack and a tab view do for the bars in `Sources/SwiftUI/ToolbarNavigation.swift`. `extension Optional: ToolbarContent where
Wrapped: ToolbarContent` follows from the return type of `buildIf`; the protocol's page does not list it. A `ToolbarContent` type of the app's own
traps when it is read.

## How to observe

- Mount a `NavigationStack` in a hosting controller as the root of a visible window of the screen's size, as the NavigationStack probes do.
  Disable animations and wait for rest before every record.
- Item content: a `Color` of fixed size with a different width for each item, its `GeometryReader` writing the global frame under the item's name,
  and `accessibilityLabel`; the order along x is then exact and free of the system font. Text buttons only where the question is the button's own
  look; keep the system font's widths out of exact comparisons.
- Content below: a flexible `Color` with a `GeometryReader` for frame and `safeAreaInsets`.
- Bar: the window tree by public UIKit API (public class names only), bar and tab bar frames and `isHidden`, the controller's
  `isNavigationBarHidden`, and the session's accessibility tree with labels, traits and frames.
- Backgrounds: sample points of the offscreen drawing of the window with an opaque background style of a saturated color, inside the bar, beside an
  item and in the status area.
- A tap cannot be delivered on the oracle's host. What a tap reaches is shown on the target by a unit test through the session: tap each item's
  accessibility frame and record which action ran, and tap between items.

## Unspecified: confirm with a probe

### Order and places

- U1. Two items in one trailing placement: is the first declared left of the second? Record x of each, for two `ToolbarItem`s, for a group of
  three, and for `toolbar` modifiers on the same view, on nested views and on sibling views (two, three, and beside a second modifier and a
  parent's).
- U2. `primaryAction`, `confirmationAction`, `destructiveAction`, `automatic` and `topBarTrailing` together, declared in an order unlike that
  list: x of each tells order by declaration from order by placement, and whether they share one shape or several.
- U3. Whether `confirmationAction` differs from `primaryAction` in shape, fill or size (a filled or tinted plate, a heavier title): frames and
  sample points of the same text button in each.
- U4. `cancellationAction`, `topBarLeading`, `navigation` alone: x, size and shape at the leading edge; two leading items: shared shape or not.
- U5. On a pushed screen: whether a `cancellationAction` or `topBarLeading` item replaces the back button, stands beside it, or is moved; where
  `navigation` goes (D9).
- U6. `principal` with no title, with an inline title, and with a large title: its frame, its width limit (a flexible view), whether the large
  title stays and whether the bar is 54 or 106; a principal item between two items of unequal width, centered on the bar or on the space left.
- U7. A toolbar in a sheet's stack with `cancellationAction` and `confirmationAction`: both frames in the sheet.
- U8. `bottomBar`: the frames of one, two and three items, with and without `Spacer`, the bar's frame, the content's safe area, and whether the
  bar exists with no `NavigationStack`. `status`: centered or not.
- U9. `keyboard`: whether an item shows with no focused field, its frame above the keyboard, and whether the keyboard's safe area grows.
- U10. `secondaryAction`: whether an item shows in the bar or behind a button, and that button's frame and label.
- U11. A `toolbar` of plain views: the placement and shape, one view and two views.
- U12. A group and a separate item in the trailing place: one shape or two (D2 gives items, not shapes).
- U13. An `if` that turns true and false again: frames and the count of `body` runs of the items.

### Visibility

- U14. Hiding the navigation bar, with the bar named and with no bar named: the bar's presence, `isHidden`, the content's frame and safe area, on the
  root and on a pushed screen, and after popping back.
- U15. Where the modifier takes effect: inside the stack, on the stack itself, or on a sibling; two modifiers that disagree (inner against outer).
  Also on the content of a `Tab` of a `TabView` that is inside the stack: whether hiding, the title mode and a bar background reach the stack's
  screen (`hidden_on_stack_or_sibling`, `title_mode_on_view_or_stack`, `background_of_tab_and_bottom_bars`).
- U16. `.visible` on a screen with no title and no item: whether a bar appears.
- U17. Hiding the tab bar from inside a tab's content and from a screen pushed there: the tab bar's frame and the content's safe area.
- U18. A variadic call with no bar: whether it hides the navigation bar (D14).

### Background

- U19. `toolbarBackground` with a color, list at rest: whether the color shows with `automatic`, with `.visible`, and after the list scrolled; the
  region it covers (status area too) and the bar's item shapes over it.
- U20. `.hidden` against `.automatic` over a list scrolled under the bar: sample points in the bar.
- U21. A background on `tabBar` and `bottomBar`; which wins of two styles.

### Title display mode

- U22. `inline` and `large` on the root: bar frame, title frame and the content's start.
- U23. A pushed screen without the modifier below a root that is `inline`, and below one that is `large`; a pushed `large` under an `inline` root
  (D17).
- U24. `inline` on the pushed view against on the stack itself; a change of the mode after mounting.

### Compilation

- C1. Plain views in `toolbar` with `if`/`else`, and a mix of a `ToolbarItem` with a plain view: whether the compiler accepts each.

## Taps, shown on the target only

A tap inside an item's shown frame runs that item's action and no other; a tap on the principal item's button runs it; a hidden bar takes no tap,
and the content under its old place does; a disabled button in the bar runs nothing. These follow the documented roles of the views; no golden
records them.

## Oracle answers

The probes named are under `SwiftUI/Toolbars`. Bar width 402, row of items 44 high.

- Shapes (U1 to U4, U12). Every item gets a cell at least 44 wide with its view in the middle; cells of one side stand 8 apart and share one
  shape that starts 16 points from the leading edge or ends 16 from the trailing one. The points beside each view are under
  [Widths](#widths) (`two_trailing_items`, `group_beside_separate_item_shapes`, `plain_two_views`). A group and a separate item share one
  shape. `SystemFont/paired_text_capsule_points` passes with 11.
- Order (U1, U2). On one side items stand in the order declared, an outer `toolbar` modifier's before an inner one's,
  and those of sibling views in the order of the views (`toolbars_on_same_and_nested_views`). On the trailing side the placement comes first: `automatic`, `topBarTrailing`, `primaryAction`,
  then `destructiveAction` and `confirmationAction` together in their declared order, from the leading end (`trailing_placements_mixed`, in two
  declaration orders and with two items of a placement). `confirmationAction` has the shape of `primaryAction`.
- Pushed screens (U5). The back button stays; `cancellationAction` and `topBarLeading` stand 12 points after it, `navigation` goes to the
  trailing side.
- Principal (U6). It stands in the middle of the bar, moved as little as needed to stay 12 points clear of the sides' cells; a flexible view
  keeps its ideal width; it hides the inline title, a large title stays; under the automatic mode a screen with a principal view has the large bar
  also without a title.
- Sheet (U7): the same bar.
- Bottom (U8). Shapes 48 high, from 42 above the content's safe end, between 28 points from the sides. A cell is at least 48 wide: its view and the
  points of [Widths](#widths) on each side (`bottom_button_shapes`). Cells of one run stand 4 apart and share a shape. Spacers cut runs and share
  the free width; of three runs the middle one is centred in the bar ([Widths](#widths)). Without them the run is centred;
  `status` takes the middle and the other items then start at the leading end. The content loses 52 points more than the safe area. A screen with
  bottom items alone has no navigation bar, and `isNavigationBarHidden` is true. Without a stack the bar is a `UIToolbar` 48 high at the safe end.
- Keyboard (U9): without a keyboard the item is evaluated at the origin and shows nowhere.
- Secondary action (U10): not in the bar; a button 46 wide ends the trailing side's shape, and the item is evaluated at the origin.
- Plain views (U11): each is an item in the automatic placement. `if`/`else` among them compiles (C1).
- A conditional item (U13) keeps the other items' evaluations.
- Visibility (U14 to U18). Hidden navigation bar: absent, `isNavigationBarHidden` true, its items not evaluated, also with no bar named. The
  modifier counts inside a screen, not on the stack; outer beats inner; `visible` shows an empty bar. A screen's word on the tab bar holds while
  it shows. A hidden bottom bar's items are evaluated at the origin.
  A `Tab`'s content reaches the navigation bar of the stack around its `TabView` with its visibility (`hidden_on_stack_or_sibling`) and its
  background (`background_of_tab_and_bottom_bars`), as with its items, but not with its title display mode: an `inline` there leaves the large
  bar (`title_mode_on_view_or_stack`). The content of a tab under the stack's bar has the bar in its top safe area (the same probe).
- Background (U19 to U21). A color of the navigation bar shows with `visible`, and with `automatic` once content is scrolled under the bar, from
  the screen's top to the bar's end; of two styles the outer one. No color shows on the tab bar or the bottom toolbar.
- Title mode (U22 to U24). `inline` gives the 54-point bar, `large` the 106-point one; a pushed screen without a mode takes the one before it;
  the modifier on the stack itself does nothing.

## Widths

Recorded by the item's app, `Tests/ToolbarWidthsApp`, whose texts use Liberation Sans (`recorded-trees.json`, iPhone, 402 points wide): the
frames of the labels and of the private views of the shapes' size, on 30 screens. A shape's width is its view's plus the points on both sides,
and at least 44 in the navigation bar and 48 in the bottom toolbar.

| Lone or shared | View | Navigation bar | Bottom toolbar |
|---|---|---|---|
| alone | a button with a `Text`, also behind modifiers | 16 | 16 |
| alone | a button with a system symbol | 6 | 6 |
| shared | a button or a `NavigationLink` | 11 | 13 |
| either | a view that is no button | 4 | 5 |

- A `NavigationLink` is a button to a bar (`shared_link_and_text_widths`).
- With hidden items beside it, a button shown alone has 10 in the navigation bar, not 16. No recording: the unit test
  `testNavigationBackButtonAndSheetTextButtonHaveTheShapeBehindThem` holds it.
- A lone button with a label that is neither a text nor an image has 10 (`confirmation_beside_primary_shape`, a rectangle in the navigation bar).
- A `Text` that shares a shape in the navigation bar is offered its whole width: `Status`, 48.33 wide, is whole beside a link, a button
  (`shared_link_and_text_widths`, `shared_button_and_text_widths`) and a text. Of two texts iOS cuts the first, `Cancel`, from 53 to 48.33
  (`shared_two_texts_widths`); no rule for that is known ([gaps](../../known-gaps/SwiftUI/Toolbars.md)).
- Any other `Text` that is no button is offered the smallest shape less its sides: 36 points wide in the navigation bar, with a height that holds one
  line (screen 8), and 38 in the bottom toolbar, where 17-point text takes two lines and 24-point text one (screens 9 to 18, 24, 25, 27, 28). It
  is cut there, whatever its length, between `Spacer`s too. A `Text` as short as `A` is whole. A control's title is no such `Text`: the target
  does not cut the title of a `NavigationLink`, of a button under a style of the app's own or of a form control.
- A button's title is not cut in the bottom toolbar, however long: the label of 401 points on screen 22 is wider than the bar leaves it.
- In the bottom toolbar, of three runs cut by two `Spacer`s the first starts at the leading end, the last ends at the trailing one and the middle
  one is centred in the bar, also when the outer ones differ in width (screens 6, 13 to 16, 23).

## Not probed

- The order of `status`, several leading placements and several `status` or `principal` items declared in other orders.
- A lone button in the bottom toolbar whose label is neither a text nor an image (the target gives it the navigation bar's 10), and a lone image
  wider than 32 points that is no system symbol.
- A `Text` in the `status` placement, not verified against the oracle ([gaps](../../known-gaps/SwiftUI/Toolbars.md)): the target does not cut it.
  A view in a bar that is no button and no `Text` is offered the bar's width.
- A button under a style of the app's own, a form control or a `Text` with a tap gesture in a bar, and a `NavigationLink` alone in one: the
  target offers each the bar's width, so that it keeps its whole title. A lone link gets a lone button's points.
- Four or more runs in the bottom toolbar (the free width is shared equally), and three runs too wide to keep the middle one centred.
- The mode of two modifiers that disagree (the outer one is used), `large` without a title, and a bottom bar in a tab view or a sheet.
- The overflow button's mark, label and menu.
- A button shown beside hidden items on its side: the target gives a text 10 points in the navigation bar. A visible text button with a hidden
  one beside it would settle it.
- A screen with a title, or a list, under a hidden navigation bar (no large title is used): the content's frame and safe area there.

## Probe coverage

71 public probes and 15 holdout probes under `conformance/probes/SwiftUI/Toolbars/` and `conformance/holdout/SwiftUI/Toolbars/`.

| Behavior | Public probes |
|---|---|
| Trailing order (U1, U2, D10) | two_trailing_items, trailing_group_three, toolbars_on_same_and_nested_views, trailing_placements_mixed, deprecated_bar_edge_names |
| Leading places, titles, pushed screens, sheets (U4, U5, U7) | leading_cancellation_alone, leading_top_bar_leading_alone, leading_navigation_alone, two_leading_items, both_edges_inline_title, pushed_cancellation_item, pushed_top_bar_leading_item, pushed_navigation_item, sheet_cancel_and_confirm |
| Principal (U6) | principal_without_title, principal_with_inline_title, principal_with_large_title, principal_flexible_width, principal_between_unequal_items |
| Shapes (U3, U12) | confirmation_beside_primary_shape, cancellation_and_destructive_shapes, group_beside_separate_item_shapes (also an image label beside a text label), text_buttons_cancel_and_done |
| Bottom, keyboard, secondary (U8 to U10) | bottom_one_item, bottom_two_items, bottom_three_with_spacers, bottom_status_beside_action, bottom_button_shapes, bottom_item_without_stack, keyboard_item_without_focus, keyboard_item_with_focus, secondary_action_beside_primary |
| Content forms (U11, U13, D3) | plain_single_view, plain_two_views, five_items_across_edges, conditional_item_appears_and_leaves |
| Visibility (U14 to U18) | hidden_navigation_bar_named, hidden_bar_without_name, hidden_bar_on_pushed_then_popped, hidden_on_stack_or_sibling, inner_and_outer_visibility_disagree, visible_bar_with_nothing_in_it, hidden_tab_bar_at_root, hidden_tab_bar_on_pushed, hidden_bottom_bar_with_items, two_bars_hidden_at_once |
| [Widths](#widths): label frames and shape ends | cancellation_text_button_widths, confirmation_text_button_widths, trailing_text_button_widths, lone_bottom_symbol_widths, grouped_bottom_symbol_widths, lone_bottom_text_widths, bottom_text_between_buttons_widths, bottom_text_between_spacers_widths, shared_link_and_text_widths, shared_button_and_text_widths, shared_two_texts_widths |
| Background (U19 to U21) | background_colour_automatic, background_colour_visible, background_hidden_over_scroll, background_two_styles, background_of_tab_and_bottom_bars |
| Title mode (U22 to U24) | title_mode_inline_root, title_mode_large_root, title_mode_pushed_under_inline, title_mode_pushed_under_large, title_mode_large_pushed_over_inline, title_mode_on_view_or_stack, title_mode_changed_after_mount |
| Declarations (C1) | compile_toolbar_members, compile_plain_view_branches |

The rules of [Widths](#widths) come from its app and the three `shared_*` probes. The other probes of its row above pass on the target under
those rules, as do the shared link and button; `shared_two_texts_widths` does not. The unit test
`test_swiftui_toolbar_widths_match_recording` runs that app on the target and compares every label frame and shape with the recording.

The holdout covers trailing and leading order with shapes, principal beside a title, a pushed screen, a sheet, the bottom bar, plain views, a
conditional item, hidden navigation, bottom and tab bars, a background over a list, the title mode and its inheritance, and the declarations.

`trailing_placements_mixed` declares the five trailing placements in one order, in the reverse order and, three placements at a time, twice
each, to tell the rank of a placement from the order of declaration.

How the probes observe: item and content frames come from a `GeometryReader`; a bar is a `UINavigationBar`, or a view whose class or superclass
reflects as `UIToolbar` (no type is named, since the target has none). A tab bar is told only by the content's frame and safe area. Shapes in a bar
are the runs of points that differ from a red backdrop. The background probes scroll a `List`.

C1's mix of a `ToolbarItem` with a plain view is not probed: by the declared types neither builder takes both, and a probe cannot hold an
expression that does not compile.
