<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TabView

Spec memo for `TabView` on iPhone: tabs written with `Tab`, the selection, the tab's label and badge, and the older form with `tabItem(_:)` and `tag(_:includeOptional:)`.
The parts left out are in [the gaps file](../../known-gaps/SwiftUI/TabView.md). Evaluation and identity are in [ViewCore](ViewCore.md) and [Updates](Updates.md), size and place in [Layout](Layout.md).

## Scope

What must match: which tab content is built and shown, the `body` counts, `onAppear` and `onDisappear` around a change of the selection, the binding writes, the frames of the content and of the bar,
what a tap on an item does, and the bar's entries for accessibility. The bar only has to look plausible (ADR-0301). At most 60 public probes, 8 more for
the colors under a tint ([Under a tint](#under-a-tint)), 9 for the window tree ([The bar in an app's window tree](#the-bar-in-an-apps-window-tree)),
and 1 for the tinted bar across a change of tab.

## Sources

Fetched 2026-12-23, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [tabview] | S/tabview, with S/tabview/init(content:), S/tabview/init(selection:content:) and their variant pages |
| [tab] | S/tab and its initializer pages |
| [content] | S/tabcontent and its member pages, S/tabcontentbuilder and its member pages |
| [item] | S/view/tabitem(_:) |
| [badge] | S/view/badge(_:) and its variant pages |
| [tabbadge] | S/tabcontent/badge(_:) and its variant pages |
| [tag] | S/view/tag(_:includeoptional:) |
| [guide] | S/enhancing-your-app-content-with-tab-navigation |

The pages describe a later SDK than the pinned oracle (iOS 26.2): they write `ContentBuilder` where the declarations here keep `@ViewBuilder`.

## Documented behavior

- D1. A tab view switches between several child views through controls that the user operates [tabview].
- D2. With a selection binding, each tab has a value, the values are unique and of one type, and the binding's value matches a tab's value. When the user selects a tab, the tab view writes that
  tab's value to the binding [tabview, init(selection:content:)].
- D3. `Tab` holds the content of one tab and its item. The item is given by a label closure, by a title with a system symbol name (`systemImage:`), by a title with an image name of the app
  (`image:`), or is empty [tab]. Titles are a `LocalizedStringKey` or a string.
- D4. `Tab(value:...)` with an optional selection type takes a non-optional value (`Value == V?`) [tab].
- D5. `tabItem(_:)` sets the bar item of the view it modifies [item]. It is marked deprecated in a later system version than the oracle's.
- D6. `tag(_:includeOptional:)` gives a view a value that a selecting container can match, for the type `V` and, unless switched off, for `V?` [tag].
- D7. A badge shows a short piece of extra information on a tab. A count of zero hides it [badge, tabbadge]; the `View` forms also hide it for `nil` [badge]. A title or string makes a `Text`.
  Styling of that `Text` has no effect in a tab view [badge].
- D8. For symbol images the outline variant is given, and the bar picks the filled variant by itself [guide].
- D9. On iPhone the tab bar is at the bottom of the screen; on iPad with iPadOS 18 it floats at the top [guide]. The iPad bar is out of scope.
- D10. No page gives the bar's size, the frame or safe area of the content, which contents are kept alive, the order of appearance events, or the accessibility entries.

## Declarations

The declarations are in `Sources/SwiftUI/TabView.swift`, the tabs' reading and layout in `TabViewLayout.swift`, the bar in `TabBar.swift`. The entries are in `api-docs/SwiftUI.json` under `SwiftUI/TabView`, the `View` members
under `SwiftUI/View` like other members of `View`. The members that are not declared are filed under the unlisted areas `SwiftUI/Tab`, `SwiftUI/TabContent`, `SwiftUI/TabContentBuilder` and `SwiftUI/TabRole`.

- `TabView` with four initializers: `content:` with views or with `TabContent`, `selection:content:` with a `Binding<SelectionValue>` and `TabContent`, and with an optional binding and views.
- `Tab`, `DefaultTabLabel`, `TabContent`, `TabContentBuilder` (`buildExpression` and `buildBlock` of 1 to 10 parts) and `TabContentBuilder.Content`; the `Tab` initializers without a role and without a `LocalizedStringResource`.
- `badge(_:)` on `TabContent` and on `View` for a count, a `Text`, a localized key and a string; `View.tabItem(_:)`.
- Our choices where the pages give nothing, each changeable after a probe: `Tab.body` is of the tab's own type; the initializers without a value have no constraint on `Value` beyond `Hashable`.

The view-content `init(content:)` has `SelectionValue == Int`: its page shows no constraint, and the oracle's compiler refused `TabView<Never, Color>` for it (its `TabContent` sibling has `Never`).

## How to observe

- Host the `TabView` as the root of a hosting controller in a visible window of the screen's size, as the NavigationStack probes do. Disable animations and wait for rest before every record.
- Steps: mount; change the selection from code through a `Binding(get:set:)` over a probe object that records every write; tap an item; return to the first tab. A tap goes through the session as in
  other behavior probes. Record after each step.
- One shared journal: binding writes, `onAppear` and `onDisappear` of each tab's content, `body` counts of the owner, of each content and of each label closure.
- Frames: a `GeometryReader` behind a flexible `Color` and behind a fixed one (100 by 60) in each tab, with `safeAreaInsets`; global coordinates.
- Bar: the window tree by public UIKit API (public class names only) and the session's accessibility tree with labels, values, traits and frames.
- Labels: draw images with `UIGraphicsImageRenderer` and pass them as `Image(uiImage:)`; text in content uses a test font. The bar's own titles use the system font, so keep their widths out of
  exact comparisons unless the probe is under the rules of `SwiftUI/SystemFont`.

## Unspecified: confirm with a probe

### Mounting and selection

- M1. At mount: whether only the selected tab's content has its `body` run and `onAppear` called, or all tabs'. Whether label closures run for all.
- M2. On a change of selection: whether the new content is built only now; the order of the old content's `onDisappear`, the new one's `onAppear` and the binding write (tap) — every order is possible.
- M3. On returning to a shown tab: whether its `@State` is kept, whether `onAppear` runs again, and whether its `body` runs again (yes or no each).
- M4. Whether a change of the binding by code and a tap give the same events; and whether a tap on the selected item writes the binding (0 or 1 writes) or calls any event.
- M5. A binding value that no tab has, at mount and after a change: which content shows (first, previous, none) and whether the binding is written.
- M6. Without a selection binding: which tab shows first, and that a tap switches.
- M7. A constant binding that ignores writes: whether a tap still switches the shown content.
- M8. A state change that reaches the content of a hidden tab: whether its `body` runs while hidden, on the next show, or at once.
- M9. The older form: tags of the selection type against `tag` on the view; a view without `tag`; a view without `tabItem` (empty item in the bar or no item); order of `tag`, `tabItem` and `badge`; an optional binding with `nil`.
- M10. A tab's title, label or badge that changes while the view is shown: whether the bar follows without rebuilding contents.

### Geometry and hierarchy

- G1. The global frame and `safeAreaInsets` of a flexible color and of a fixed color in the content, with and without `ignoresSafeArea()`: whether the content reaches the screen's bottom and what the
  bottom inset is (the home indicator's 34, the bar's height plus it, or another value).
- G2. The bar's frame, the frames of its items for 1, 2, 3 and 5 tabs, and the public classes in the window tree (whether a `UITabBarController` child is visible).
- G3. Items with title only, image only, both, and neither; whether a large image is scaled and to which size; whether an image is tinted as a template or keeps its colors.
- G4. A navigation stack inside a tab: frames of its bar and content, and whether each tab keeps its own path.

### Badge

- B1. Count 0, 1, 100, a negative count; an empty string; `nil` in the `View` forms: whether a badge exists, and its text.
- B2. The badge of a `Tab` against the `View` form on a `tabItem` view and on a `Tab`'s content: whether each reaches the item.
- B3. Where a badge shows in the accessibility entry: in the value, in the label, or as its own node; its frame.

### Accessibility and tap

- A1. The entries of the bar: number of nodes, their order, labels (title, or image's name, or empty), traits (button, selected), values and frames; whether a container node holds them; whether hidden tabs' contents are absent.
- A2. A tap inside an item and in the gaps between items: which selects.

### Types

- T1. The printed type of a `TabView` built without a selection (`SelectionValue` `Never`, `Int` or another) and of one with `tabItem` views, for the compile probe.

### Drawing

The bar is drawn plausibly; sample points can record its background and the colors of the selected and unselected items in the light and the dark style. These serve as a guide and need no exact match (ADR-0301).

The target's look, none of it recorded for this bar: a plate of one color with the fill, shadow and rim of a navigation bar's shapes
([NavigationStack, "The shadow and the rim"](NavigationStack.md#the-shadow-and-the-rim)), (251, 251, 255) in the light style and (25, 25, 25)
in the dark one; no glass material. Titles and the badge's text are drawn in the frames of their labels.

When a pushed destination hides the tab bar, the mounted bar stays at its original frame with alpha zero. The full-width host view remains visible, and popping restores the bar's alpha to one. In `pushed_page_hides_tinted_bar`, the destination scroll view spans the window and includes the bottom safe area and the 50-point inset in its adjusted bottom inset.

## Under a tint

[View.tint(_:)](https://developer.apple.com/documentation/swiftui/view/tint(_:)) says the color replaces the accent color for the view and its
contents, and [ShapeStyle.tint](https://developer.apple.com/documentation/swiftui/shapestyle/tint) that the style shows the current tint. Neither says
what a tab bar colors. The answers, each from the named `tint_*` probe:

- U1. The selected item's image and title take the tint of the tab view's environment as the bar shows it: in the light style 10 levels
  (of 255) below the tint in each channel, in the dark one about 27 above it, clamped to the range (`tint_bar_around_light`,
  `tint_bar_around_dark`). The unselected items are (25, 25, 25) and (243, 243, 243), neither the tint nor the label color. A badge stays
  the system's red with white text. Another selection and another tint move the colors at once.
- U2. A tint on the tab view colors the bar as one around it does, and wins over one around it (`tint_bar_on_tab_view`).
- U3. A tint on a tab's content, or on a view inside it, leaves the bar alone, with and without a tint around the tab view
  (`tint_in_tab_content_alone`, `tint_in_tab_content_under_outer`).
- U4. A plain button's title, a switch that is on, a shape filled with `.tint` and a text in that style take the tint as written, not as the
  bar shows it, in the selected tab and in tabs shown later; a tab's own tint wins inside it, also after the outer one changes
  (`tint_content_inherits_light`, `tint_content_inherits_dark`).
- U5. With no tint the bar treats the accent color as a tint: (0, 126, 245) for the selected item in the light style, where a shape filled
  with `.tint` is (0, 136, 255) (`tint_absent_tab_view`).

Each sample of an image or title is the pixel of its frame farthest from the frame's corner; of a badge, the most saturated pixel and the one farthest
from it in the middle of the text's frame. These probes draw the screen several times and take longer than a second on the target, and
more than the harness's limit in a build without optimization.

## Oracle answers

Named probes are public ones of `conformance/probes/SwiftUI/TabView/`.

### Mounting and selection

- M1: at mount only the selected content's body runs and only it appears (`mounted_content_first`); every label closure runs, and again with each evaluation of the owner (`mounted_label_closures`).
- M2: on a change by code the new content is built then, and it appears before the old one disappears (`selection_change_events`, `visit_three_tabs`).
- M3: a tab shown again keeps its state, appears again, and does not run its body again (`return_keeps_state`, `visit_three_tabs`).
- M5: a value no tab has shows the first tab, at mount and after a change (`missing_value_at_mount`, `missing_value_after_change`). The same holds for `nil` (`optional_value_tabs`, `old_form_optional_selection`).
- M6, the mount: without a binding the first tab shows (`unbound_activate`, `old_form_unbound`).
- M8: a hidden tab's own state change waits until it is shown (`hidden_tab_own_state`); new input from the owner reaches a tab shown before while it is hidden (`hidden_tab_input_change`).
- M9: `tag` and `tabItem` select as `Tab` values do; a view without a tag is shown only as the first; a view without `tabItem` keeps an empty slot; `badge` may stand on either side of them (`old_form_*`).
  With `includeOptional: false` a tag still answers an `Int` selection and does not answer an `Int?` one (`old_form_tag_without_optional`).
- M10: a changed title or badge shows without the content being built again (`title_changes_shown`, `badge_changes_shown`).
- T1: without a selection, `SelectionValue` is `Never` for `Tab` content and `Int` for views (`unbound_selection_type`; the compiler's diagnostic on `compile_tab_view_forms`).

### Geometry and hierarchy

- G1: the content lies in the safe area with the bar's 49 points added to the bottom inset: at 402 by 874, the frame (0, 62, 402, 729) with insets 62 and 83 (`content_flexible_frame`); it reaches the screen's edges when it ignores the safe area (`content_ignores_safe_area`).
- G2: the hosting controller has a child controller (`host_child_controllers`).
- G4: a navigation stack in a tab ends its content at the same bottom inset and keeps its path while another tab shows; hiding the tab disappears the shown screen (`navigation_inside_tab`, `navigation_paths_per_tab`).

### Badge

- B1: 0, `nil` and an empty string show nothing; a negative count shows its digits (`badge_zero_negative`, `badge_strings`, `badge_old_form_nil`, `badge_text_values`).
- B2: the `View` form reaches the item from a `tabItem` view and not from a `Tab`'s content (`old_form_modifier_order`, `badge_view_on_content`).

### The bar's geometry

From `bar_*`, `item_*` and `badge_*`, at 402 by 874; the bar's top is the content's bottom.

- Item middles, from the screen's middle, by their number: 0; ∓43; 0 and ∓85.67; ∓42.17 and ∓126.83; −137.83, −68.75, 0.17, 68.42 and 137.67. The fourth of four is not recorded by an image: it mirrors the first, a choice.
- An image needs its width and 32, and so does a title (the 32 around a title is a choice). While the widest need fits every item, all are that wide (`item_large_image`, `elements_second_selected`).
  Else an item that needs more than its place keeps its need and the others share the rest of the screen's width less 58 (`elements_content_labels` records that the gaps beside the long title are the wider ones).
- A keyboard leaves the bar at the bottom, under it, and the content ends above the keyboard: with a field focused, the content's frame is (0, 62, 402, 477) with a bottom inset of 335 and the titles stay where they rest (`content_flexible_frame`).
- A title's center is 45 below the bar's top. A picture's center is 24 below it over a title and 31 alone; its left edge rests on a whole point.
- A symbol's image view has its own size by name (`bar_two_items`, `bar_five_items`, `bar_symbol_sizes`; the table is in `TabBar.swift`), its middle 24 below the bar's top (`star` 23.17, `gear` 23.83).
  `gear.fill`, `magnifyingglass.fill`, `calendar.fill` and `list.bullet.fill` show no image (`bar_symbol_sizes`). A name without a recording takes 29 by 29, a choice of the target's look.
- A badge starts 4.67 before its image's trailing edge, or 4 before the middle of an item with a title alone; it is 6 below the bar's top, 18.33 high and at least as wide.
- A count of 1000 and above is written with grouping (`badge_counts`).
- Of two `badge` or two `tag` modifiers on one view the innermost counts (`old_form_modifier_order`).
- A `tag` and a `badge` that end the body of a tab's custom view reach the tab, with `tabItem` outside: its badge shows before the tab does, and selecting the tag shows it (`old_form_modifier_order`).
  A `tabItem` there gives the tab its label in the same way (`old_form_tags`). A title can be recorded at two places less than a point apart; the probes that met it record one title midway between them, and the target's two layers stand at one place.
- A system symbol given to `tabItem` as `Image(systemName:)` is drawn in the bar as a `Tab`'s `systemImage:` is, and a `tint`
  on the tab view colors the selected item (`SymbolImages/drawn_box_tab_items`; its box differs as the gaps file of that
  area says, and [Under a tint](#under-a-tint) has the colors).

### Accessibility and tap

- A1: under the probe host, a walk of the window's views found no accessibility element in any TabView probe; the host is no accessibility client.
- A2, and the tap of M4, M6 and M7: not observed, since no public call delivers a touch.

## The bar in an app's window tree

From app scenario recordings of the simulator, of one `TabView` with two tabs of asset images and titles under a tint, upright
and in landscape, and from the nine public tree probes below. The probes record views of selected public classes.

- In portrait the `UITabBar` spans the window and extends from the content's bottom to the window's bottom (83 points at
  402 by 874). It holds a tinted image group, the selected item's view with two children, then the plain image group
  (`tree_one_and_two_tabs`, `tree_three_tabs_tinted`, `tree_five_symbol_tabs`). The second child of the selected view has a NaN
  corner radius. The plain images have black tint in light style and white tint in dark style (`tree_drawn_images_dark`).
  The target paints its selection highlight separately from the recorded selected view. The tinted title is painted
  inside that highlight and the plain title remains in the plain item, for two drawing layers.
- The selected view moves to the selected item. Its frame is the item expanded by 4 points horizontally and inset by 4 vertically
  in the upright app recording. Badge labels appear after their corresponding images in both groups and have clear backgrounds.
  An item with only a title can have a 1 by 2/3 point image view (`tree_title_or_image_badges`, `tree_selection_change`).
- In landscape the bar's container spans the window from the plate's top to the window's bottom
  (874 by 64 at (0, 338) in the app recording). Its 44-point plate rests on the bottom safe area. The 36-point items have 4-point gaps and
  end margins, and lay out 6 points, the image, 8 points, the title in 12-point medium, 12 points. The selected view takes the
  item's frame. Setting only the window's vertical size class to compact in portrait leaves the bar 83 points high, with upright
  item geometry (`tree_compact_height`).
- In `Tests/TabBarTreeApp/recorded-trees.json`, `turn`, `lines` and `longer` show the same plate at (228, 338), 417.67 by 44,
  in an 874 by 402 window. The selected view follows the first, second and third item with the same 36-point height and width
  as the item. It holds a public view with two same-sized public descendants, the last with a NaN corner radius.
  Both image groups show the star at 22.33 by 20.67 and the drawn images at their original 24 by 20. The image-only item places
  its image 24 points from the leading edge and 18 from the trailing edge. Both groups of the title-only item have a 1-by-1
  image at (5, 18) and begin the title at (14, 11), relative to the item. The badge starts at the item's top, near its trailing
  edge. The badge labels use 12-point text in both orientations, with a recorded height of 14.33 points.
  The `Lines` tab takes its title and drawn image from a `Label`. The `turn-back` step restores
  the 402 by 874 window and the upright geometry with the long title still selected. The `rows` step selects the first
  item and restores the list. The repeat recording in commit `cd3ac806d8`, after the fixture began configuring its scene
  explicitly, reproduced all six trees.
- A `List` or `ScrollView` reaching under the bar has three edge-effect views before its indicator. The first two follow
  the scroll container's width, extending through the side safe areas where the viewport reaches them (`turn` and `lines`).
  They start 64.8 points above the bar and end with the screen. The second is black with alpha 0. The image starts 4.8 points
  lower, is 240 points wider than the first two views, and is centered vertically on the screen's bottom
  with alpha 0.01 (`tree_list_under_bar`, `tree_scroll_view_under_bar`). In the start scenario, step 6 retains all three
  views with zero effective alpha when the content ends above the effect. Steps 4, 5 and 7 have an exposed effect.
  List indicator geometry belongs to SwiftUI/ListIndicator.
- Under the tinted tab view in the app recording, the list backing views and the bottom edge-effect views inherit the
  orange tint (`launch`, `turn`, `rows` and `lines`).

### The window tree probes

The window-tree probes record, of the views of public UIKit classes in the window, the order and depth, the frame, alpha, hidden flag,
corner radius (`"NaN"` where it is no number), background, tint and a label's text. A view of another class is left out, and its public
descendants count as its ancestor's; a view whose class name ends in `Cell` is left out with all it holds.

The `tree_toolbar_items_regular_height` and `tree_toolbar_items_compact_height`
recordings have the same public node sequence for an empty toolbar, a trailing
text button and a trailing symbol button within each orientation. None of those
cases has a hidden, zero-size image above the bar.
The compact probe requests rotation before mounting its first window and
records an 874-by-402 landscape window. In a scene without a window, the
target uses the application's supported orientations for that request.

| Probe | Input |
|---|---|
| `tree_one_and_two_tabs` | one and two tabs with symbols and short titles |
| `tree_three_tabs_tinted` | three tabs, one title long, under a tint |
| `tree_five_symbol_tabs` | five tabs with symbols |
| `tree_drawn_images_dark` | drawn template and original images, under a tint, dark |
| `tree_title_or_image_badges` | a title alone, an image alone and both, each with a badge |
| `tree_selection_change` | the second of three tabs selected, with a badge; before and after selecting the first |
| `tree_list_under_bar`, `tree_scroll_view_under_bar` | a `List` and a `ScrollView` that reach under the bar |
| `tree_compact_height` | the window's vertical size class overridden to compact; both, title alone, image alone, a badge |

## Not probed

Each takes the behavior that assumes the least.

- A tap on an item writes the tab's value, the selected item's too (D2); a tab without a value of the selection's type is not selected by a tap. Settled by a real touch with a binding that records its writes.
- A `tabItem` inside the body of the view in a `Tab`; the target traps. Settled by a probe that records the bar's labels of such a tab.
- A `tabItem`, `tag` or `badge` below another modifier inside such a body, or in one branch of a condition there; the target traps. Settled by a probe with each.
- Which custom views' bodies run before their tab shows: the target runs one whose body type ends in `tabItem`, `tag` or `badge`, and no other. A `tag` inside a body against one outside on the same view: the inner counts, as on one view. Settled by body counts.
- An item's rectangle is its share of the bar's width. Settled by touches beside and between items.
- Under an accessibility client each item is an element with its title as label, its badge as value and the traits button and, if selected, selected. Settled by a recording under a client.
- A count is formatted by the current locale; a locale written into the environment is not followed. Settled by a probe under another locale.
- The colors and shapes of the bar (ADR-0301).
- The selected item of a bar with no tint in the dark style: the target shifts the system's blue there as it shifts a tint. A dark
  sample of it would settle it.
- A tint of a color outside sRGB, or with an opacity below 1, in the bar: the target shifts and clamps the components and keeps the
  opacity. Samples of each would settle it.

## Probe coverage

The public probes are under `conformance/probes/SwiftUI/TabView/` (78). The holdout set covers the same behaviors with other inputs, except those of
`tint_*` and `tree_*`, which it does not cover.

| Points | Public probes |
|---|---|
| Declarations | `compile_*` |
| M1–M3 | `mounted_*`, `selection_change_events`, `return_keeps_state`, `visit_three_tabs` |
| M4, M7 | none for a tap (see below) |
| M5, M6 | `missing_value_*`, `unbound_activate` |
| M8, M10 | `hidden_tab_*`, `title_changes_shown`, `badge_changes_shown` |
| M9 | `old_form_*`, `optional_value_tabs`, `string_values` |
| G1, G2 | `content_*`, `bar_*`, `host_child_controllers`; long titles at 2 and 5 items in `elements_*`, by relations only |
| G3, G4 | `item_*`, `navigation_*` |
| B1–B3 | `badge_*` |
| A1, A2 | none (see below) |
| T1, drawing | `unbound_selection_type`, `title_colors_*` |
| U1–U5 | `tint_*` |
| The window tree | `tree_*` |
| A tinted bar across a change of the selection from code: bar, window insets, colors of the items' titles and pictures, appearance of the contents | `tint_window_tree_across_switch` |
| A page pushed on a `NavigationStack` in a tinted tab that hides the bar, and popped: the bar, the scroll views and their insets, the full-width views at the bottom of the window (beyond the area's bound, under the allowance of `HumanApp/Conversations`, ADR-0376) | `pushed_page_hides_tinted_bar` |

How the probes observe, within what "How to observe" allows:

- No public call delivers a touch. The `activate_*` probes and others call `accessibilityActivate()` on the element that carries the item's label, but found no such element, so they observe no tap. A tap and the entries for accessibility need tests of the target's own, or a recording under an accessibility client.
- A badge's label is centered in a shape whose width follows the system font's text, so probes of word, styled and negative badges record only the text and the row of a badge. `badge_counts` records the places of short counts and, after a change, the texts of 999 and above.
- Where a bar holds four or five items, a title can be found twice, less than a point apart. Those probes record one title per item and take the item's place from its image view.
- The places of items beside a long title follow that title's width in the system font. `elements_*` record titles, rows, image sizes and whether each gap between images is wider than usual, and no horizontal place.
- `bar_symbol_sizes` records the image view's size for 24 common symbol names, outlined and filled. It does not cover every symbol name: sizes of symbol images at large belong to the area of those images.
- What a touch writes (on an item, on the selected item, between items) has no probe. It needs a real touch or a recording of an app under an accessibility client, and neither is a probe request.
- The bar is read as the labels and image views below the window (the contents draw neither) and as the accessibility elements of the views. The `tree_*` probes record a window-wide tree snapshot. The `tint_*` probes sample pixels of the bar.
- `tint_window_tree_across_switch` finds the bar by the class name `UITabBar`. Before and after it changes the selection from code, it records the bar's frame, alpha, layer opacity and tint, the distinct frames of the views inside it that are as wide as it, and the color drawn in each title and picture. It takes no snapshot of the whole window and reads no accessibility element (A1). The visible bar spans the window and has the unshifted custom tint. In both readings its frame reaches the bottom of the window from the top of the tab items, while the walk finds no descendant as wide as the bar.
