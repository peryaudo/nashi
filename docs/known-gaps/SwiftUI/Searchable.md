<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/Searchable

The behavior this area covers is in [the memo](../../spec/SwiftUI/Searchable.md): text set through the binding of `searchable(text:)` after mount, in a navigation stack, and
what the field and the content show then. The field at rest is in [SearchableField](SearchableField.md). The following is not covered. "Declared" means the name exists on the
target and traps when used; otherwise it has no declaration. Pages read 2026-12-20 under https://developer.apple.com/documentation/swiftui; the page `search` lists them.

## Presented search (the step `search` of the first app's scenario)

The target applies P1–P6 of the memo. `tools/app-scenario clean-architecture-swiftui --steps 1` still reports these for the step `search`:

- Text widths of the replacement font: the insertion point is at x 118 and the anchor below it at x 119; the recording has 115.333 and 116.333.
- The vertical scroll indicator of the hidden track: the recording has it 229 points high at y 237, the target 7 points at y 459. Neither the goldens nor the one recorded
  tree give the rule for its length under a presented search, so the resting rule is kept. After `back` it records 139 points at y 327. A recording of presented search with lists of several lengths would settle it.
- What the image of the hidden button below the screen (P5) draws is unknown; the target shows no image there.
- The `accessibility` entries the comparison names for the overlay controls.
- The overlay controls, which already differ in the step `launch`. The keyboard's safe area moves them ([KeyboardSafeArea](../../spec/SwiftUI/KeyboardSafeArea.md)).

Not verified: keyboard height, capsule margins and material span on another screen size or orientation; the drawing of the close cross, the insertion point's blink and
the material; editing views of a `UITextField` outside search (none are added); `searchable` without a navigation stack; scrolling a presented list.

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
- The keyboard as a thing that takes input (it is only drawn, [KeyboardLook](../UIKit/KeyboardLook.md)) and the clear-image tap action. The resting clear-image geometry is modeled from the SystemFont transitions.
- Search in a `NavigationSplitView`, in a `TabView`'s search tab, on iPad and Mac.

## A query written while no body reads it

A state written after mount and passed to `searchable` only as a binding does not reach the field on the target: no body depends on the
value, so none is evaluated again. This is open, not verified against the oracle: a probe that writes such a state after mount and records
the `text` of the `UISearchTextField` would settle it, and it needs a new oracle request.

## Feedback and degenerate input

- A binding whose setter changes the value it is given, so that field and state may not come to rest, and very long or non-printing text: at most the probes the first review
  round holds; they may fail on the target with their goldens unchanged, and their oracle and target results are to be listed here.

## Public probe differences

The revised Searchable judge reported 19/20 passing, with one failure and no traps. Font registration resolved the row geometry differences. The isolated environment probes and the two inactive dismissal cases pass. The target-only session typing test also passed again, and the SearchableField judge reported 23/23 passing.

- `state_on_appear`: owner, content and row evaluation counts, ordered body and appearance events, field text, binding writes and final frames now agree. The content and outer preference subscribers each record five event-log snapshots on the oracle and two on the target. The intermediate preference values are absent from the golden; the existing preference delivery implementation emits callbacks for changed values, and the target does not yet model the additional intermediate layout preference changes. The review probe set is closed, so this remains open here.

The Searchable quarantine-repair item's public judge again reported 19/20 passing, with `state_on_appear` failing on the same two preference-event counts. It reported no quarantined public cases.

The final SystemFont judge reported 17/68 passing, 49 failures and 2 quarantined. The separately rerun resting_searchable_untitled case passed after restoring fractional-point magnifier geometry. The SystemFont transition snapshots still have the system navigation title width differences documented in [SearchableField](SearchableField.md). The judge reports 74.333333 points on the oracle versus 77.666667 on the target for the large title, and 37 versus 39 for the inline title. The affected transition probes are:

- `search_transition_batched_binding`, `search_transition_binding_update`, `search_transition_dismiss_empty`, `search_transition_dismiss_search_only`, `search_transition_equal_binding`
- `search_transition_initial_binding`, `search_transition_is_searching_only`, `search_transition_key_clear_prompt`, `search_transition_key_empty_prompt`, `search_transition_key_prompt`
- `search_transition_search_environment`, `search_transition_state_on_appear`, `search_transition_string_clear_prompt`, `search_transition_string_empty_prompt`, `search_transition_string_prompt`

The appearance snapshot also has the preference-event difference above. The two previously quarantined SystemFont cases remain `search_transition_clear_binding` and `search_transition_dismiss_inactive`, with no golden. Other pre-existing SystemFont differences are in [SystemFont](SystemFont.md).

## Quarantine repair

The selected quarantined observation has been replaced at its existing inputs through the discard procedure. The replacement keeps query, binding and settled-content behavior covered by the public probes. The historical quarantine record establishes that the simulator runs disagreed, but does not include the individual run documents, so the differing observations cannot be identified retrospectively from that record. The oracle recording step ran again in commit `1dd25f49c5`. The subsequent public judge still reported 19/20 passing, with only `state_on_appear` failing on the two preference-event counts documented above. The landing judge verifies quarantine clearance under PROMPT.md §7.2.

## The first app's later steps

`tools/app-scenario clean-architecture-swiftui` runs every step to its end. `country` matches. For `back`, which returns to the presented search (memo P7), it reports
the same differences as for `search`: the hidden indicator's length and position, the widths of the replacement font and the keyboard's shift of the content's
controls. The differences after the sheet are in [Sheet](Sheet.md#the-first-apps-pushed-screens). The comparison of `launch` reports the magnifier image of the field
([SearchableField](SearchableField.md#the-first-apps-launch-the-magnifier-open)).

## The first app's focused search field

The steps `search` and `back` of `tools/app-scenario clean-architecture-swiftui` differ in two frames each: the insertion point
and the anchor under it (memo P4). Both follow the typed text's width in the 17-point regular system font. The recording gives
"Canada" 57 points; the substitute face measures it 59.666667, so the frames are 118 and 119 points from the leading edge for
115.333333 and 116.333333. No golden records the advances or pair adjustments of the system font at this size and weight, and
the label tolerance of the app comparison (tools/comparator/README.md) does not reach these views. The inputs that would settle it:
`NSString.size(withAttributes:)` with `UIFont.systemFont(ofSize: 17)` for every printable ASCII character, every ordered pair of
them, and longer strings.
