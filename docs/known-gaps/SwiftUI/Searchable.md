<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Searchable

The behavior this area covers is in [the memo](../../spec/SwiftUI/Searchable.md): text set through the binding of `searchable(text:)` after mount, in a navigation stack, and
what the field and the content show then. The field at rest is in [SearchableField](SearchableField.md). The following is not covered. "Declared" means the name exists on the
target and traps when used; otherwise it has no declaration. Pages read 2026-12-20 under https://developer.apple.com/documentation/swiftui; the page `search` lists them.

## Not verified against the oracle

- Text typed into the field through `nashi type`, focus by a tap, and `dismissSearch` while the user interacts (memo U1–U5). The oracle's host app cannot focus the field or
  deliver keys by public API ([TouchEvents](../../spec/UIKit/TouchEvents.md), [TextInput](../../spec/UIKit/TextInput.md)). The target's unit tests check these against the
  documentation only; they are never a statement that the target matches the simulator.
- How many binding writes one typed string makes, and in which order the field and the state change while typing.

## Named by the goal as left out

- Search scopes: `searchScopes(_:scopes:)`, `searchScopes(_:activation:_:)`, `SearchScopeActivation`.
- Suggestions: `searchSuggestions(_:)`, `searchSuggestions(_:for:)`, `searchCompletion(_:)`, `SearchSuggestionsPlacement`.
- Tokens: `searchable(text:tokens:placement:prompt:token:)`, `searchable(text:editableTokens:placement:prompt:token:)`,
  `searchable(text:tokens:suggestedTokens:placement:prompt:token:)`, and their `isPresented:` forms.
- Placement options other than `automatic`: `SearchFieldPlacement.navigationBarDrawer`, `navigationBarDrawer(displayMode:)`, `sidebar`, `toolbar`, `toolbarPrincipal`,
  `SearchFieldPlacement.NavigationBarDrawerDisplayMode`. Their entries are under `SwiftUI/SearchFieldPlacement`.

## Not named by the goal

- `searchable(text:placement:prompt:)` with a `LocalizedStringResource` prompt (iOS 16); Nashi's SwiftUI does not declare that overload.
- `searchable(text:isPresented:placement:prompt:)`: presenting and dismissing search from a `Bool` binding.
- `onSubmit(of: .search)` and submission of the query; `searchPresentationToolbarBehavior(_:)`, `SearchPresentationToolbarBehavior`, the find navigator
  (`findNavigator(isPresented:)`, `findDisabled(_:)`, `replaceDisabled(_:)`, `FindContext`).
- The cancel button, the keyboard, and the layout of the active field (where the capsule moves while focused).
- Search in a `NavigationSplitView`, in a `TabView`'s search tab, on iPad and Mac.
- The declared prompt overloads (`LocalizedStringKey`, `StringProtocol`), `EnvironmentValues.isSearching`, `EnvironmentValues.dismissSearch` and
  `DismissSearchAction.callAsFunction()` are declared and trap until implemented; the memo's T12–T15 decide them.

## Feedback and degenerate input

- A binding whose setter changes the value it is given, so that field and state may not come to rest, and very long or non-printing text: at most the probes the first review
  round holds; they may fail on the target with their goldens unchanged, and their oracle and target results are to be listed here.

## Public probe differences

None recorded yet: the area has no goldens.
