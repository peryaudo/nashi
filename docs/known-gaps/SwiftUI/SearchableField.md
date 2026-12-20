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
  `SearchFieldPlacement.NavigationBarDrawerDisplayMode`. `SearchFieldPlacement` and `automatic` are declared.
- The other `searchable` overloads: prompt as `LocalizedStringKey` or as a string, `isPresented:`, tokens, editable tokens, suggested tokens; `searchSuggestions`,
  `searchScopes`, `searchCompletion`, `searchToolbarBehavior`, `searchPresentationToolbarBehavior`, `searchDictationBehavior`, `onSubmit(of: .search)`;
  `EnvironmentValues.isSearching` and `dismissSearch`; `SearchUnavailableContent` and `ContentUnavailableView.search`.
- `RefreshAction` with `callAsFunction()`, and `EnvironmentValues.refresh`; so a probe cannot read whether `refreshable` set the environment value.
- `ToolbarItemGroup`, `ToolbarSpacer`, `toolbar(_:for:)`, `toolbarBackground`, `toolbarVisibility`, `toolbarRole`, and identified toolbars.
- Search on iPad and Mac, in a `NavigationSplitView`, and the search tab of a `TabView`.

## Open after review

None yet.

## UIKit control inspection

- `searchable_uikit_default` and `searchable_uikit_prompt` await the UIKit declarations of `UISearchBar` and `UISearchTextField`, including text and placeholder access. The oracle records zero search bars and one search text field at (33, 803, 336, 38) with empty text and the respective placeholders "Search" and "Find". The target fails to compile these walks.
- `refreshable_uikit_list` and `refreshable_uikit_fixed` await `UIRefreshControl` and `UIScrollView.refreshControl` (see [UIScrollView](../UIKit/UIScrollView.md)). The oracle records one control and one attached scroll view for the list, with the control at (0, 116, 402, 60), and zero controls and attachments for the fixed view. The target fails to compile these walks.

## Public probe differences

The area judge recorded 3/22 passing. The three compile-only probes pass. The following mounted cases use `Color.blue` for the second row, a member of the partially declared `Color` type that the target does not expose. The target gives a compiler diagnostic and no records. The oracle gives the following content frames and a single evaluation of each content body, zero binding writes and zero handler calls.

| Probes | Oracle content frame |
|---|---|
| `unmodified_list`, `refreshable_titled`, `toolbar_empty_builder`, `toolbar_empty_view`, `toolbar_counted_empty`, `refreshable_uikit_list` | (0, 168, 402, 672) |
| `searchable_titled`, `searchable_automatic`, `searchable_prompt`, `searchable_stack`, `first_screen_chain`, `first_screen_reordered`, `searchable_uikit_default`, `searchable_uikit_prompt` | (0, 168, 402, 620) |
| `searchable_untitled` | (0, 116, 402, 672) |
| `searchable_outside` | (0, 62, 402, 778) |

The fixed-color cases compile. `searchable_fixed` and `refreshable_fixed` record the expected geometry and counts, but the oracle's large and inline navigation title widths are 74.333333 and 37 points, while the target gives 77.666667 and 39 points. The target's navigation title text measurement differs from the oracle. The search capsule is represented by a rounded view containing the search text and symbol; the full glass hierarchy is still open.
