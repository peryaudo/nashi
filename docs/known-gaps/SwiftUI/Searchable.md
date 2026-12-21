<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Searchable

The behavior this area covers is in [the memo](../../spec/SwiftUI/Searchable.md): text set through the binding of `searchable(text:)` after mount, in a navigation stack, and
what the field and the content show then. The field at rest is in [SearchableField](SearchableField.md). The following is not covered. "Declared" means the name exists on the
target and traps when used; otherwise it has no declaration. Pages read 2026-12-20 under https://developer.apple.com/documentation/swiftui; the page `search` lists them.

## Not verified against the oracle

- Text typed into the field through `nashi type`, focus by a tap, and `dismissSearch` while the user interacts (memo U1–U5). The oracle's host app cannot focus the field or
  deliver keys by public API ([TouchEvents](../../spec/UIKit/TouchEvents.md), [TextInput](../../spec/UIKit/TextInput.md)). The target's unit tests check these against the
  documentation only; they are never a statement that the target matches the simulator. The target test is
  `BuildTests.test_searchable_session_typing` in `Tests/NashiBuildTests/test_build.py`. The targeted unit-test run reported one test passed. It observes the query and filtered matches after `nashi type`, the field text and responder state through UIKit, and the empty query and resigned responder after dismissal.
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

## Feedback and degenerate input

- A binding whose setter changes the value it is given, so that field and state may not come to rest, and very long or non-printing text: at most the probes the first review
  round holds; they may fail on the target with their goldens unchanged, and their oracle and target results are to be listed here.

## Public probe differences

The Searchable judge on the implementation reported 6/18 passing, with 12 failures and no traps. The failing public probes are:

- `batched_binding`, `binding_update`, `clear_initial_query`, `equal_binding`, `key_clear_prompt`, `key_prompt`, `string_clear_prompt`, `string_prompt`: row widths differ. The probes name BIZUDGothic-Regular without registering it; the target's font registry resolves an unregistered name through the system-font fallback. In the judge output, Apple is 43.666667 points (oracle 42.666667), Apricot 53 (oracle 59.666667), and Banana 58.666667 (oracle 51). This requires probe setup to register the named font, as the SwiftUI/List multiline probe does, before the row widths can be compared.
- `dismiss_empty`, `dismiss_initial_query`, `search_environment`: the same row widths differ, and the initial content body count is 1 on the target versus 3 on the oracle. The combined environment reader does not isolate the source of the additional evaluations.
- `state_on_appear`: the same row widths differ. The target evaluates Banana and Cherry before the ancestor's appearance action sets the query, whereas their body counts are absent from the oracle record.

The SystemFont judge reported 17/66 passing, 47 failures and 2 quarantined. The transition snapshots with recorded goldens that remain failing are:

- `search_transition_batched_binding`, `search_transition_binding_update`, `search_transition_dismiss_empty`, `search_transition_equal_binding`, `search_transition_key_clear_prompt`, `search_transition_key_prompt`, `search_transition_search_environment`, `search_transition_state_on_appear`, `search_transition_string_clear_prompt`, `search_transition_string_prompt`: the row width differences above also affect the full snapshots. The environment and appearance cases retain the count differences.
- `search_transition_initial_binding`, `search_transition_key_empty_prompt`, `search_transition_string_empty_prompt`: the judge reports differing initial tree node sequences. For nonempty search text the oracle snapshot has a distinct editing region and a clear-button image; the target still displays the query in its hosted search label instead. The same structural difference appears in the nonempty initial trees of the clear-prompt and equal-binding cases.

The already quarantined SystemFont cases are `search_transition_clear_binding` and `search_transition_dismiss_inactive`. They have no recorded golden. The earlier SystemFont gaps remain in [SystemFont](SystemFont.md).
