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

- `searchable_uikit_default` and `searchable_uikit_prompt` await the UIKit declarations of `UISearchBar` and `UISearchTextField`, including text and placeholder access. The other search probes record the structural snapshot and geometry independently of those types.
- `refreshable_uikit_list` and `refreshable_uikit_fixed` await `UIRefreshControl` and `UIScrollView.refreshControl` (see [UIScrollView](../UIKit/UIScrollView.md)). The other refresh probes record geometry, handler calls and the structural snapshot independently of those declarations.
