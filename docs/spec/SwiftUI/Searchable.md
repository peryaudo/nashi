<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/Searchable

Spec memo for `searchable(text:…)` after mount, in a `NavigationStack` on the iPhone screen of the pinned oracle: text that the app puts into the bound state shows in the
search field and the content that filters on it updates; text that the user types reaches the binding. The field at rest (frames, placeholder, binding writes at mount) is in
[SearchableField](SearchableField.md), whose oracle answers this memo builds on. The stack and bar are in [NavigationStack](NavigationStack.md), the list in [List](List.md),
evaluation in [ViewCore](ViewCore.md) and [Updates](Updates.md), focus and key input in [TextInput](../UIKit/TextInput.md), and the `nashi type` command in
[SessionRequests](../NashiHost/SessionRequests.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/Searchable.md).

## Scope

What must match: the structural snapshot, the global frames collected through `GeometryReader` and a `PreferenceKey`, the public UIKit reads of the search field, the number of
binding writes and the `body` counts after each step, for views whose updates come to rest and of ordinary sizes (PROMPT.md §9.1 M11). Text the probe itself places (rows,
prompt) takes a test font named explicitly; whatever must stay in the system font (the field's own text and placeholder, the bar's title) is probed under
`SwiftUI/SystemFont`. The probe set closes after the second review round.

Typing into the field cannot be driven in the oracle's host app: no public call there focuses the field by a touch or delivers keys to it
([TouchEvents](../UIKit/TouchEvents.md), [TextInput](../UIKit/TextInput.md)). Typed text is therefore checked on the target only, by unit tests written after the documentation
below, and is named in the gaps file as not verified against the oracle.

## Sources

Fetched 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [search] | S/view/searchable(text:placement:prompt:)-18a8f (read for [SearchableField](SearchableField.md)) |
| [search.all] | S/view/searchable(text:placement:prompt:) (the page that lists the four prompt overloads) |
| [search.key] | S/view/searchable(text:placement:prompt:)-1bjj3 |
| [search.string] | S/view/searchable(text:placement:prompt:)-co5e |
| [topic] | S/search |
| [guide] | S/adding-a-search-interface-to-your-app (read for [SearchableField](SearchableField.md)) |
| [perform] | S/performing-a-search-operation |
| [activation] | S/managing-search-interface-activation |
| [isSearching] | S/environmentvalues/issearching |
| [dismissSearch] | S/environmentvalues/dismisssearch |
| [DSA] | S/dismisssearchaction, with its member S/dismisssearchaction/callasfunction() |
| [SF] | the public goldens of `SwiftUI/SearchableField`, as that memo cites them |

## Documented behavior

### The binding

- D1. The `text` binding is both what the field shows and what it edits: the field reads the app's state and writes edits back into it [search] [search.key] [search.string].
  The app owns the storage, `@State` in a view or a published property of an observable model that several views share, and so sees each change [perform].
- D2. The modifier does no filtering. The app derives what its content shows from the text (the article's example filters a collection by a case-insensitive substring test and
  returns everything for an empty query) [perform].
- D3. The article advises updating results as people type, so that search feels responsive, and, where an update is costly, either reducing how often it runs or waiting for the
  query to be submitted [perform]. No page says when, relative to keystrokes, the binding is written, nor how often.
- D4. No page says what the field shows when the app changes the bound text without the user, nor whether the field writes such a value back. These are the questions T1–T4.

### Prompt overloads

- D5. Four overloads differ only in the type of `prompt`: an optional `Text` (default `nil`), a `LocalizedStringKey`, any `StringProtocol` value, and a
  `LocalizedStringResource` [search.all]. The key and string forms are available from iOS 15 [search.key] [search.string]; the resource form is listed from iOS 16 on the
  overview page [search.all]. The key is looked up for localization; the string form is shown as given [search.key] [search.string]. A string literal as prompt selects
  the key form by Swift's overload rules (the non-generic overload wins over the generic one).
- D6. Without a prompt the placeholder is "Search" [guide]; with `Text("Find")` it is "Find" ([SF], S8 of [SearchableField](SearchableField.md)).

### Activation

- D7. `EnvironmentValues.isSearching` (read-only, iOS 15) tells whether the user is searching. It turns true when the user first taps or clicks into the field and false when the
  user cancels or the app calls `dismissSearch` [isSearching] [activation].
- D8. The value is set in the environment of the view the modifier is applied to and does not flow up: a view in the modified subtree sees it, the view that applies the
  modifier (or its parent) does not [isSearching] [activation]. Its default value is not stated.
- D9. `EnvironmentValues.dismissSearch` (read-only, iOS 15) is a `DismissSearchAction`, a main-actor, sendable struct whose only member is `callAsFunction()` [DSA]
  [dismissSearch]. Calling it ends the search interaction: `isSearching` becomes false, the field's text is cleared and the field loses focus [dismissSearch] [DSA]. It does
  nothing when the user is not interacting with a search field, and it must be read inside the searched subtree; from a parent or from a sheet's own hierarchy it has no
  effect, so a sheet gets it passed as a value [dismissSearch] [activation].
- D10. `searchable(text:isPresented:placement:prompt:)` lets the app present and dismiss search through a `Bool` binding; on iOS the field is focused while search is
  presented [activation]. It is not declared; see the gaps file.

## Recorded by earlier items

From [SF] (cited there as S1, S5, S7, S8, S10), on a screen of 402 by 874 points, a titled `List` in a `NavigationStack` with `searchable(text:)` and empty text at rest has:
the search capsule at 28, 798, 346, 48 at the bottom; the bar at 0, 62, 402, 106; the content at 0, 168, 402, 620 with content insets 168, 0, 86, 0; one
`UISearchTextField` at 33, 803, 336, 38 with text `""` and placeholder "Search"; no `UISearchBar`; zero binding writes; and each counted body evaluated once.
These are the earlier field-at-rest observations. The Searchable oracle results below include the public scroll view reporting zero contentInset.

## Questions for the probes

Every point below was unspecified by the documentation. The Oracle answers section records the observed answers. Each states the candidates a probe tells apart. Unless a case says otherwise the
mount is that of "Recorded by earlier items", with a list of the rows `"Apple"`, `"Apricot"`, `"Banana"`, `"Cherry"` filtered as in D2, each row a `Text` in a named
test font at a fixed height, and the text owned by the view in `@State`, which the probe changes through a setter captured in its journal between steps.

### Text set through the binding

- T1. After the model's text is set to `"ap"` and the run loop rests: the `text` of the one `UISearchTextField` is `"ap"`, or still `""` (the field read the binding only at
  mount).
- T2. In the same step: the number of writes through the binding's setter is 0 (the field does not echo the value), 1 (it echoes it once), or more.
- T3. In the same step: the placeholder label in the snapshot is hidden or absent while the text is not empty, or still shown; `UITextField.placeholder` still reads "Search", or
  `nil`.
- T4. In the same step: the capsule, the text field and the bar keep the frames of the rest state, or the field moves (for example to the top, as when the user activates it)
  and the bar changes.
- T5. In the same step: the rows the list shows are the two that match (`"Apple"`, `"Apricot"`) at the frames the first two rows had, and the list's content frame and insets are
  unchanged, or rows or insets differ.
- T6. `body` counts after the step: the owner of the text and the filtered content are evaluated once more and each row that stays is not evaluated again; or more evaluations
  (for example a second pass caused by a write-back, T2).
- T7. Setting the text back to `""`: the field reads `""` again, the placeholder shows again, all four rows return at their rest frames, and the counts grow by one evaluation of
  the owner and the content; or otherwise.
- T8. Setting the text to the value it already has: no body is evaluated again and no write happens, or the owner is evaluated again.
- T9. Text non-empty before mount (`"ch"`): at mount the field shows `"ch"`, only `"Cherry"` is listed, and no write happens; or the field starts empty or writes `""`.
- T10. Two sets in one step, `"a"` then `"ap"`, before the run loop rests: the field ends at `"ap"` with one evaluation of the owner, or with two.
- T11. A searchable view whose text is a `@State` of the view itself, changed from inside its own body's subtree by an `onAppear` that sets it once: the field and the content show the
  new text after rest, with the same answers as T1–T6.

### Activation without the user

- T12. `isSearching` read by a view inside the modified subtree: `false` at rest, and still `false` after T1 (the app's text alone does not activate search), or `true`.
- T13. `isSearching` read by the view that applies the modifier: `false` throughout (D8), or the same as inside.
- T14. `dismissSearch()` called from inside the subtree after T1, while the user does not interact: the text stays `"ap"`, no write happens and the rows stay filtered (D9,
  "nothing when not interacting"); or the text is cleared and the binding written `""`.

### Prompt overloads

- T15. `prompt: "Find"` (key form) and `prompt: someString` with the value `"Find"` (string form): the placeholder reads "Find" as with `Text("Find")` in [SF], with the same
  snapshot; or differs. The field's own placeholder text stays in the system font, so its full snapshot belongs under `SwiftUI/SystemFont`.

## Typed text (target only)

Documented behavior that the target's unit tests check after `nashi type`, never compared with an oracle:

- U1. Focusing the field by a tap through the session makes it the first responder, and `isSearching` of a view inside the subtree turns true (D7).
- U2. Each text delivered to the focused field ends in the bound state: after typing `"ap"` the model reads `"ap"` and the content shows the matching rows (D1, D2).
- U3. The field shows what was typed: the `UISearchTextField`'s `text` is the bound text.
- U4. After typing, calling `dismissSearch()` from inside the subtree sets `isSearching` false, clears the text so that the binding reads `""`, and resigns the field (D9).
- U5. How many binding writes one `nashi type "ap"` makes (one per character or one in all) is not documented; a unit test asserts only the final value.

The target-only `BuildTests.test_searchable_session_typing` checks these outcomes through the live session's tap and type commands. Its focused run passed; these observations have no oracle comparison.

## How to observe

- Mount as [SearchableField](SearchableField.md) says: a hosting controller that is the root of a visible window of the screen's size, a `NavigationStack` with a titled `List`,
  `GeometryReader`s in the backgrounds whose frames a `PreferenceKey` collects, and `ProbeRunLoop` until no change comes, before each record.
- Own the text in `@State` and expose its setter through the journal. Pass `Binding(get:set:)` that counts each call of the setter, so writes by the field are counted apart from the probe's own sets. The observable-model example in [perform] uses wrappers that are listed as gaps in [ViewCore](../../known-gaps/SwiftUI/ViewCore.md) and [Updates](../../known-gaps/SwiftUI/Updates.md). The state-backed setup exercises the same binding and filtering behavior.
- Register `BIZUDGothic-Regular` from `conformance/fonts` for each observation using CoreText as in `SwiftUI/List/multiline_text_rows`, verify that UIKit resolves the face, and name it explicitly on every row `Text`. Give rows a fixed height. Restore registration after the observation on Darwin.
- Reach UIKit by public API only: walk the views with `as?` to the one `UISearchTextField`, and record its `text`, `placeholder` and global frame, and the count of
  `UISearchBar`s. Read the private nodes (placeholder label, glass) only through the structural snapshot.
- Read `isSearching` in a counted child view and in the owner; call `dismissSearch` from a child that captured it.
- Record after each step: collected frames, UIKit reads, write count and the body counts of the owner, the content and each row. The activation probes also record `isSearching`. The corresponding SystemFont probes collect the full structural snapshot after each step, including the field and navigation title in the system font.
- Public cases cover an update, clearing, an equal assignment, initially non-empty text, two assignments before rest, a one-time on-appear assignment, activation reads and inactive dismissal, and key and string prompts with empty and non-empty values. The holdout coverage repeats filtering and clearing, batched assignments, an equal assignment followed by inactive dismissal, and a string prompt with clearing, using other inputs.

## Declarations

| Entry | Area | Target |
|---|---|---|
| `View.searchable(text:placement:prompt:)` with `Text?` | `SwiftUI/View` (existing) | text set after mount as T1–T14 answer |
| `View.searchable(text:placement:prompt:)` with `LocalizedStringKey` and with `S: StringProtocol` | `SwiftUI/View` | implemented; T15 |
| `EnvironmentValues.isSearching`, `EnvironmentValues.dismissSearch` | `SwiftUI/EnvironmentValues` | implemented; T12–T14 and U1, U4 |
| `DismissSearchAction`, `callAsFunction()`, `Sendable`, `SendableMetatype` | `SwiftUI/Searchable` (all members transcribed) | implemented |
| `SearchFieldPlacement` and its members | `SwiftUI/SearchFieldPlacement` | moved out of this area, since its members are not transcribed whole |

The `LocalizedStringResource` overload is not declared; see the gaps file. Compile probes for the new entries are named in `api-docs/SwiftUI.json` under
`SwiftUI/Searchable/` (`compile_DismissSearchAction`, `compile_environment_search`, `compile_searchable_prompts`).

## Presented search

What the screen shows while the field is focused is recorded by one oracle observation: the step `search` of `apps/clean-architecture-swiftui/recorded-trees.json` (a
titled `List` with `searchable(text:)` in a `NavigationStack`, a toolbar item, 402 by 874 points; the field is tapped and a word typed). It is not a probe of this area.
No documentation page read above gives this geometry. The target applies it to any focused search field of a hosted navigation screen:

- P1. The navigation bar, both titles and the toolbar items are gone. The list's top inset is the safe area's 62 points, so an inset-grouped list without a header starts
  35 points below it (y 97).
- P2. The keyboard takes 335 points from the bottom of the window. The field's capsule is 48 points high, 12 points above the keyboard and 12 from the leading edge; a round
  48-point close button follows it, 12 points apart and 12 from the trailing edge. The field is inset 5 points in the capsule. The list's bottom inset ends 10 points above
  the capsule.
- P3. The lower material region starts 64.8 points above the capsule, as at rest, and ends 64.8 points below the keyboard's top; its image starts 4.8 points into it and is
  centred on its end. The upper material region is gone.
- P4. The field holds the compact magnifier, a 2 by 22 insertion point after the text (text origin 124/3, y 8), two hidden selection ends at the text origin and an empty
  anchor 3 points below the insertion point; the clear image keeps its place from the trailing edge.
- P4a. While the search is presented a second scroll view, private and in a private superview, is under the hosting view,
  visible with alpha 1 (`SwiftUI/List/searchable_indicator_presented_state`, `searchable_second_scroll_class`,
  `searchable_second_scroll_visibility`). The target makes the view that holds P4's insertion point, selection ends and
  anchor that scroll view. That this view is the one iOS scrolls is not established; its frame and content size did not
  agree between the oracle's runs.
- P5. A hidden bar with one 45-point button lies below the screen. What it is for is unknown. The button's image view has its frame at (34/3, 35/3), 67/3 by 21, and its
  layer position at (67/6, 21/2), with an identity transform. The target gets both with an anchor point of (-1/134, -1/18); the recording does not hold the anchor point.
- P6. A row removed by the filter keeps its cell, hidden. This also shows in `SwiftUI/SystemFont/search_transition_binding_update`, without a presented search.
- P7. Pushing a destination from the presented search takes the field and the keyboard away, and going back presents the search again: the query kept, the field focused,
  and the clear image before the magnifier among the field's subviews (steps `country` and `back` of the same recording; `docs/first-app-trees.md`). The target keeps
  the session presented while a pushed screen covers it.

The close button calls the dismissal of D9 (clear the text, resign the field), which [isSearching] describes for the user's cancel.

## Oracle answers

The public goldens in Searchable record the following answers.

- T1–T6: `binding_update` records field text "ap", unchanged placeholder property "Search", zero writes, unchanged field and bar frames, and the two matching rows at their original frames. Owner and content counts rise from 1 to 2, and row counts stay 1. The corresponding SystemFont `search_transition_binding_update` tree drops the placeholder label for nonempty text and includes the editing region and clear-button image.
- T7: `clear_initial_query` starts with "ap" and returns all four rows at their rest frames on clearing, with no binding writes and owner/content counts of 2.
- `search_transition_clear_ch_row_view_frames` records Cherry, 51 points wide, at the first row's place (32, 183) under the query "ch", and all four rows back at their first frames after clearing. Its widths are those of BIZUDGothic-Regular, which it and the other `clear` and `dismiss_inactive` SystemFont transitions register for the observation, so their results do not depend on what ran before them.
- T8: `equal_binding` records unchanged counts and no writes on equal assignment.
- T9: `initial_binding` records the initial bound value in the field with no binding writes.
- T10: `batched_binding` records "ap", with owner and content counts of 2 and zero writes.
- T11: `state_on_appear` records "ap", owner and content counts of 2, and only Apple and Apricot evaluated once each.
- T12–T13: `search_environment` records false in both owner and child before and after the assignment. Content counts are 3 and 5, owner counts 1 and 2.
- T14: `dismiss_empty` records zero writes and unchanged counts. `dismiss_initial_query` records clearing "ap" with one write of "", despite isSearching remaining false. This contradicts the inactive dismissal description in D9 for the nonempty query.
- T15: `key_prompt` and `string_prompt` record "Find" as the placeholder before and after setting the query. The empty key and string prompt probes (`key_empty_prompt`, `string_empty_prompt`) record a nil placeholder with a nonempty query.

The first clear and inactive-dismissal probes disagreed between oracle runs and were discarded via conform; their replacements begin with nonempty text. The quarantine repair retains filtering and clearing coverage using settled row membership as well as bound and displayed text, binding writes, and the resting UIKit field and container observations. The oracle recording step ran again in commit `1dd25f49c5`; it did not change the public goldens. The public observations above therefore still apply. Quarantine clearance is subject to the landing judge.

## Review-round oracle observations

- The revised strict probes and their SystemFont counterparts register BIZUDGothic-Regular. The revised `binding_update` golden records that registration succeeded, and the strict row widths remain 42.666667, 59.666667, 51 and 51 points for Apple, Apricot, Banana and Cherry.
- `is_searching_only` agrees with `binding_update`: owner and content counts are 1 at mount and 2 after assigning "ap". Both isSearching reads stay false. In `dismiss_search_only`, owner counts are also 1 and 2, but content counts are 3 and 5, and an action is present at both observations. Thus the extra content evaluations in the combined `search_environment` case are associated with the dismissal action rather than the Bool environment value. The target models attachment and displayed-query publication as separate action revisions for mounted dismissal environment properties; the oracle records counts, not its internal model. The dismissal probes capture the environment property in a closure, without evaluating its wrapped value in the body, and still record the extra evaluations.
- The revised `state_on_appear` records the event order owner with empty query, content with empty query, appearance assignment to "ap", owner and content with "ap", Apple row, Apricot row. Before the appearance assignment the content observer records one event-log snapshot and the outer observer two. After the second content evaluation but before the row bodies, content records three and outer two. After the rows, each observer (including both row observers) records one. The probe records the event-log snapshots without the intermediate preference values.
- The full SystemFont trees record an initial nonempty query with a 20-by-20 clear image before the magnifier (e.g. `search_transition_initial_binding`). When a previously empty field is assigned a nonempty query, the clear image is 19.666667 by 19 and follows the magnifier (`search_transition_binding_update`). In `search_transition_key_clear_prompt` the initial clear image remains in the tree after clearing and the magnifier measures 20.333333 by 18.666667. These dimensions exclude the surrounding private containers.

## SystemFont quarantine repair observations

The independent replacement recording families for the original empty → `"ap"` → empty transitions establish these additional answers:

- T7: `search_transition_clear_binding_field_state` records the bound and field text returning to empty, no writes, the placeholder property remaining `"Search"` and zero search bars throughout. `search_transition_clear_binding_view_frames` records all four rows returning at their original frames. `search_transition_clear_binding_uikit_layout` records unchanged bar, field and scroll frames and zero scroll insets. The corresponding `search_transition_clear_binding_body_counts` probe was quarantined and subsequently discarded, so exact body counts for this transition remain unspecified.
- T14: `search_transition_dismiss_inactive_field_state` records empty bound and field text after dismissal, one write of `""` and false activation in both owner and child throughout. This extends the observed contradiction of D9 to a query assigned after mount. `search_transition_dismiss_inactive_view_frames` records all four rows returning to their original frames, and `search_transition_dismiss_inactive_uikit_layout` records unchanged UIKit frames and zero scroll insets.

The inactive-dismissal body-count recording was quarantined because three oracle runs did not agree, then discarded in the settled-state follow-up below.

## Returning row observations

The oracle has no repeatable answer for the rule governing retaining or reevaluating returning row bodies. The SystemFont row lifecycle probes keep the original searchable list, named row identity, layout and three capture phases. They count each row's `onAppear` callbacks and `body` evaluations. Both counts are cumulative and keyed by row name, with the query recorded at each capture. The original and reverse starting orders are tested with both `"ap"` (two matching rows) and `"ch"` (one matching row):

- `search_transition_clear_ap_row_body_counts`, `search_transition_clear_ap_row_appearances`, `search_transition_clear_ch_row_body_counts` and `search_transition_clear_ch_row_appearances` start with Apple, Apricot, Banana, Cherry.
- `search_transition_clear_ap_reordered_row_body_counts`, `search_transition_clear_ap_reordered_row_appearances`, `search_transition_clear_ch_reordered_row_body_counts` and `search_transition_clear_ch_reordered_row_appearances` start with Cherry, Banana, Apricot, Apple.

Three of the initial combined lifecycle probes were discarded through `tools/conform --discard` after their oracle runs disagreed. The replacement probes above record either cumulative body counts or cumulative appearance counts with the same query and view setup, so each family receives its own three-run oracle verdict.

All four listed `row_appearances` probes have goldens. Each records one appearance for every row before and after filtering. Clearing `"ap"` increases the appearance counts of Banana and Cherry to 2, and clearing `"ch"` increases those of Apple, Apricot and Banana to 2. Retained rows stay at 1 for both starting orders. These goldens establish the appearance callback behavior for returning rows.

All four listed `row_body_counts` probes were quarantined because three oracle runs did not agree. The original `search_transition_clear_binding_body_counts` and `search_transition_clear_ch_row_lifecycle` probes were also rechecked with a further 0.12-second run-loop interval without a model assignment. Both were quarantined and their previous goldens were removed by the oracle. The count observations from those previous sources are historical evidence only. Exact body reevaluation counts and the retention of returning row bodies remain unspecified by the repeatable oracle observations.

The six isolated body-count probes were subsequently discarded under ADR-0075 and replaced with `search_transition_clear_ap_row_settled_body_evaluations`, `search_transition_clear_ap_reordered_row_settled_body_evaluations`, `search_transition_clear_ch_row_settled_body_evaluations`, `search_transition_clear_ch_reordered_row_settled_body_evaluations`, `search_transition_clear_binding_settled_body_evaluations` and `search_transition_dismiss_inactive_settled_body_evaluations`. All six public goldens record false for the owner, content and every named row during the unchanged 0.12-second interval after settling the final clear or dismissal for 0.12 seconds. The combined `search_transition_clear_ch_row_lifecycle` was quarantined because the recorded transition totals vary on the simulator, and is discarded (ADR-0075). Its appearance and settled-state observations have separate goldens.

## Not probed

- Typed text, focus by touch, the cancel button and `dismissSearch` during interaction: the oracle's host app cannot drive them (U1–U5 only on the target).
- A binding whose setter rewrites the value it receives (for example to upper case) so that the field and the state may keep feeding each other; at most the probes the first
  review round holds, named in the gaps file.
- Presented search on another screen size or orientation, without a `NavigationStack`, or with a list long enough to scroll: the recorded tree of P1–P5 settles one screen.
  A probe would need to focus the field, which the oracle's host app cannot; an app scenario with those inputs would settle them.
- After P7, a pop by the app's own change of the path, a destination with its own `searchable`, `dismissSearch` or a change of the bound text while the search is
  covered, and whether the field was focused before the push by anything but the typing. An app scenario with those steps would settle them.
- Very long text, text with newlines, and non-printing characters; other screen sizes and orientations; iPad and Mac layouts.
- The intermediate preference values during the list shell and row appearances in the revised `state_on_appear` sequence, as distinct from its recorded event-log snapshots. The probe set is closed.
