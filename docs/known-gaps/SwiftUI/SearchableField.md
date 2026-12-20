<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/SearchableField

The behavior this area covers is in [the memo](../../spec/SwiftUI/SearchableField.md): the search field, the refresh modifier and an empty toolbar item at rest. The following
is not covered. Unless marked "declared", the name has no declaration on the target; "declared" means that it traps when used. Pages read 2026-12-20 under
https://developer.apple.com/documentation/swiftui; the pages of `SearchFieldPlacement` and `View` list the rest.

## Left out by the item's goal

- Typing into the search field, focusing it, cancelling, and text set through the binding after mount, with what the content shows then. The backlog item `SwiftUI/Searchable` has them.
- The pull gesture of `refreshable(action:)`, the progress indicator while the handler runs, and when the handler is called. No public call delivers a touch in the oracle's host app
  ([TouchEvents](../../spec/UIKit/TouchEvents.md)).
- The content of toolbar items: any view inside a `ToolbarItem`, its capsule's width and the place of the item's content. The first app's item ([trees](../../first-app-trees.md)) is
  one such and is not compared by this area.

## Not named by the goal

- Placements other than `automatic`: `SearchFieldPlacement.navigationBarDrawer`, `navigationBarDrawer(displayMode:)`, `sidebar`, `toolbar`, `toolbarPrincipal`, and
  `SearchFieldPlacement.NavigationBarDrawerDisplayMode`. `SearchFieldPlacement.automatic` is implemented.
- The other `searchable` overloads: prompt as `LocalizedStringKey` or as a string, `isPresented:`, tokens, editable tokens, suggested tokens; `searchSuggestions`,
  `searchScopes`, `searchCompletion`, `searchToolbarBehavior`, `searchPresentationToolbarBehavior`, `searchDictationBehavior`, `onSubmit(of: .search)`;
  `EnvironmentValues.isSearching` and `dismissSearch`; `SearchUnavailableContent` and `ContentUnavailableView.search`.
- `RefreshAction` with `callAsFunction()`, and `EnvironmentValues.refresh`; so a probe cannot read whether `refreshable` set the environment value.
- `ToolbarItemGroup`, `ToolbarSpacer`, `toolbar(_:for:)`, `toolbarBackground`, `toolbarVisibility`, `toolbarRole`, and identified toolbars.
- Search on iPad and Mac, in a `NavigationSplitView`, and the search tab of a `TabView`.

## Open after review

The navigation list's top material and search field's bottom material are not fully represented in the target tree. Their geometry at other screen sizes and in a scrolled state is open, as are the font-dependent title and placeholder widths. The existing [NavigationStack gaps](NavigationStack.md) describe the navigation title font and list snapshot differences.

## UIKit control inspection

- `searchable_uikit_default` and `searchable_uikit_prompt` await the UIKit declarations of `UISearchBar` and `UISearchTextField`, including text and placeholder access. The oracle records zero search bars and one search text field at (33, 803, 336, 38) with empty text and the respective placeholders "Search" and "Find". The target fails to compile these walks.
- `refreshable_uikit_list` and `refreshable_uikit_fixed` await `UIRefreshControl` and `UIScrollView.refreshControl` (see [UIScrollView](../UIKit/UIScrollView.md)). The oracle records one control and one attached scroll view for the list, with the control at (0, 116, 402, 60), and zero controls and attachments for the fixed view. The target fails to compile these walks.

## Public probe differences

The area judge recorded 4/22 passing after the row color setup was repaired. `compile_refreshable`, `compile_searchable`, `compile_toolbar_empty`, and `searchable_outside` pass. The four UIKit inspection cases above fail to compile. The other fourteen cases report differences only in the structural snapshot. No difference is reported in their recorded geometry, binding writes, refresh calls or body counts.

| Probes | Oracle content frame | Oracle versus target public snapshot nodes |
|---|---|---|
| `unmodified_list`, `toolbar_empty_builder`, `toolbar_empty_view`, `toolbar_counted_empty` | (0, 168, 402, 672) | 9 versus 6 projected nodes. The oracle shows the two row backgrounds, expanded title, material views and image, scroll indicator, inline title and bar foreground. The target records two row backgrounds, expanded title, a view, inline label and a view. |
| `refreshable_titled` | (0, 168, 402, 672) | 10 versus 7 projected nodes. The oracle also includes the refresh region with its hidden activity view and status label. The target records two row backgrounds, expanded title, two views, inline label and a view. |
| `searchable_titled`, `searchable_automatic`, `searchable_prompt`, `searchable_stack` | (0, 168, 402, 620) | The oracle includes upper and lower material views and images, scroll indicator and search icon. The target projects eight nodes, two row backgrounds, expanded title, a view, inline label, bar view, image view and placeholder label. |
| `first_screen_chain`, `first_screen_reordered` | (0, 168, 402, 620) | The oracle includes the upper and lower material, search icon and inactive refresh region. The target projects nine nodes, two row backgrounds, expanded title, two views, inline label, bar view, image view and placeholder label. |
| `searchable_untitled` | (0, 116, 402, 672) | The oracle includes both navigation material regions, scroll indicator, bar foreground and search icon, without title labels. The target projects four public views, the image view and placeholder label. |
| `searchable_fixed` | (141, 463, 120, 30) | The oracle projects two title labels, a view and an image view. The target additionally projects a placeholder label. |
| `refreshable_fixed` | (141, 489, 120, 30) | Title widths differ as below. |

`refreshable_fixed` records the expected geometry and counts, but the oracle's large and inline navigation title widths are 74.333333 and 37 points, while the target gives 77.666667 and 39 points. The target's navigation title text measurement differs from the oracle. The search capsule is positioned within a bottom region and contains a text label and locally drawn magnifier. Its projected snapshot still differs from the oracle's glass hierarchy.
