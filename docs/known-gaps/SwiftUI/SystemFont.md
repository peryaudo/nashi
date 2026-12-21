<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/SystemFont

System-font probes accompany [SwiftUI/Text](Text.md). The refreshed probe set establishes the environment alignment values, empty text height, and public font and Text equality. The target agrees with these observations. The updated mixed-neighbor spacing also passes. The earlier target run covered 19 probes and reported 16 passing. The NavigationView item adds 13 title snapshots, all failing on font metrics in the latest 16/32 run. See [NavigationView](NavigationView.md) for their names and measured differences. All five segmented picker ideal-size probes pass within the system-font tolerance. The three remaining failures are described below.

- `bold_styles`: each of the refreshed oracle and target `Font` and `Text` equality comparisons distinguishes the emphasis and explicit weight values. The bold caption2 sample still measures 41.666667 points on the oracle and 39.333333 on the target. The two system weights use the same configured bold face, and its glyph widths differ from the oracle font. The exact rendered weight cannot be independently identified by the public APIs in scope.
- `unknown_face_comparison`: the oracle records widths 41, 68 and 108.666667 at 12, 20 and 32 points, with width comparisons to different system weights varying by size. The target uses the configured system fallback, whose regular-through-medium weights share a face. For example, the oracle records false for the comparison with medium at 12 and regular at 20, while the target records true. The comparisons do not uniquely identify the oracle fallback face, and its precise metrics remain open.

- `list_section_titles`: the oracle records an explicit Text header width of 94 points, while the target records 91.333333. The remaining frame coordinates, row body counts and scroll geometry agree. The width depends on the configured system font metrics, which still differ from the oracle.

The preceding SearchableField run also includes nineteen resting search, toolbar and refresh snapshots. `resting_searchable_untitled` passes and eighteen titled snapshots retain the large and inline navigation title width discrepancies. Their names, expected and actual measurements are recorded in [SearchableField.md](SearchableField.md#revised-probe-results). The judge reports 17/38 passing overall.

The Searchable review adds the transition snapshots listed in [Searchable.md](Searchable.md#public-probe-differences). The final SystemFont judge reports 17/68 passing, 49 failures and 2 quarantined. The untitled resting search snapshot still passes; the titled transitions retain the system-font title width differences, and the appearance transition also records the preference-delivery difference detailed there.

## Quarantined search transitions

Current public quarantine comprises the following seven recordings. Exact counts remain nonrepeatable under §7.2, including after independently recording appearances and adding a further settling interval:

- `search_transition_dismiss_inactive_body_counts`
- `search_transition_clear_binding_body_counts`
- `search_transition_clear_ch_row_lifecycle`
- `search_transition_clear_ap_row_body_counts`
- `search_transition_clear_ap_reordered_row_body_counts`
- `search_transition_clear_ch_row_body_counts`
- `search_transition_clear_ch_reordered_row_body_counts`

The original two combined transition probes have been replaced. Ten independent replacement probes now pass on the target, covering field state, UIKit layout, view frames and returning-row appearances. The two structural replacements have repeatable goldens but retain the navigation title metric differences described below. The remaining combined lifecycle case includes appearance counts as well as the nonrepeatable body-count family, with the appearance counts independently verified by `search_transition_clear_ch_row_appearances`.

Before the probe repair, the SystemFontQuarantined implementation-phase judge reported 17/68 passing, 49 failures and two quarantined public probes. The two quarantine entries said that three oracle runs did not agree. Neither had a public golden.

- `search_transition_clear_binding` observes an initially empty `searchable(text:)` binding, assigns `"ap"`, then assigns `""`.
- `search_transition_dismiss_inactive` observes an initially empty searchable binding, assigns `"ap"`, then calls `dismissSearch()` while inactive.

The corresponding strict Searchable probes, `clear_initial_query` and `dismiss_initial_query`, begin with a nonempty query and record successful oracle observations, as described in [the Searchable memo](../../spec/SwiftUI/Searchable.md#oracle-answers). Those observations do not establish which records vary in the quarantined SystemFont sequences. The probe author needs to isolate the varying records and retain stable observations of the transitions, with three matching oracle runs required under PROMPT.md §7.2 before quarantine can be cleared. Until then, there is no SystemFont golden against which to judge these cases.

The probe repair discards the two quarantined public ids through `tools/conform --discard` and asks the same transitions under new names, each with one independent recording family. The `search_transition_clear_binding_*` and `search_transition_dismiss_inactive_*` probes retain the original setup and step sequence. Their suffixes identify the records:

- `field_state` records the bound text, writes, public field text and placeholder, search bar count, and, for dismissal, the owner and child activation readings.
- `uikit_layout` records navigation bar, search field and scroll view frames and scroll insets.
- `body_counts` records the cumulative body evaluations.
- `view_frames` records the local and outer geometry preferences.
- `structure` records the complete structural snapshots.

The oracle produced goldens for nine of the ten public replacement probes. `search_transition_dismiss_inactive_body_counts` remains quarantined because its three oracle runs did not agree. The independent count recording already excludes frames, field state and snapshots, so the remaining disagreement is within cumulative body evaluations. Without repeatable counts, exact inactive-dismissal evaluation counts for this sequence cannot be judged under §7.2.

The first replacement-probe judge reported 23/76 passing, 52 failures and one quarantined. Both `field_state`, both `uikit_layout` and both `view_frames` replacements pass. Three new failures accompany the 49 pre-existing differences described above:

- `search_transition_clear_binding_body_counts` was a target difference in that judge. The later oracle run quarantined it and removed its golden, so its exact counts are historical observations rather than current requirements.
- `search_transition_clear_binding_structure` and `search_transition_dismiss_inactive_structure`: the initial large title width is 74.333333 points on the oracle and 77.666667 on the target, and the inline title measures 37 versus 39. These are the existing system-font metric differences.

The initial follow-up lifecycle probes recorded body evaluations and appearances together while clearing `"ap"` or `"ch"` in the original or reversed starting order. Three of the four cases were quarantined because three oracle runs did not agree:

- `search_transition_clear_ap_row_lifecycle`
- `search_transition_clear_ap_reordered_row_lifecycle`
- `search_transition_clear_ch_reordered_row_lifecycle`

The fourth case, `search_transition_clear_ch_row_lifecycle`, initially received a golden and failed on the target. The later oracle run quarantined it and removed its golden. The field-state and geometry results remain available independently of the lifecycle counts.

The initial lifecycle judge reported 23/80 passing, 53 failures and four quarantined. The sole additional target failure is `search_transition_clear_ch_row_lifecycle`; the other 52 failures are the earlier differences described above.

The combined lifecycle recording made it impossible to tell which family caused those three disagreements. The quarantined lifecycle probes were discarded via `tools/conform --discard`. Independent `row_body_counts` and `row_appearances` replacements cover both filters and both starting orders, initially retaining the combined case that had received a golden.

All four appearance-only observations now have goldens. For both starting orders, clearing `"ap"` increases the appearance counts of Banana and Cherry to 2, and clearing `"ch"` increases those of Apple, Apricot and Banana to 2. Rows that remain in the filtered list keep an appearance count of 1. The four body-count recordings, which contain only cumulative body counts and the query text, still disagree across three oracle runs:

- `search_transition_clear_ap_row_body_counts`
- `search_transition_clear_ap_reordered_row_body_counts`
- `search_transition_clear_ch_row_body_counts`
- `search_transition_clear_ch_reordered_row_body_counts`

The corresponding appearance goldens record the same query sequence in each case. The disagreement is confined to the body-count recording family, including for the original `"ch"` sequence that previously produced a combined golden. The oracle does not establish deterministic per-row reevaluation counts, even after separating appearance callbacks and changing filter and order. Exact body counts cannot be made into repeatable assertions on the evidence available. All stable appearance observations have their own goldens. The four isolated body-count probes and `search_transition_dismiss_inactive_body_counts` remain quarantined under §7.2.

The independent-family judge reported 27/85 passing, 53 failures and five quarantined. All four new `row_appearances` probes pass on the target. The 53 failures are unchanged from the preceding run.

The two previously goldened count cases, `search_transition_clear_binding_body_counts` and `search_transition_clear_ch_row_lifecycle`, failed on the target in the earlier judges. Their sources retain all original records and add a capture after a further unchanged 0.12-second run-loop interval to test settling. Both revised probes are now quarantined by the oracle because three runs did not agree. Neither id was in `conformance/PASSING.txt`. Thus even rechecking the original sequences with a further settling observation does not establish repeatable exact reevaluation counts. The oracle has seven public count or lifecycle recordings quarantined, enumerated above, including these two. The repeatable field-state, geometry, structure and appearance observations remain available separately.

The final SystemFont judge reports 27/85 passing, 51 failures and seven quarantined. The only new nonquarantined failures relative to the initial judge are `search_transition_clear_binding_structure` and `search_transition_dismiss_inactive_structure`, which record the existing title font metric differences. All four returning-row appearance probes and all six replacement field-state and layout probes pass.

### Settled-state follow-up

All seven public probes listed above are still recorded in `conformance/quarantine.txt` with the reason `oracle: 3 runs did not agree`. Source inspection shows that each count recording uses cumulative evaluations from window creation. A further run-loop interval in the two probes that already have a `settled` capture does not reset those counters, so variation from earlier evaluations remains in the final reading.

The next oracle observation needs to distinguish quiescent evaluation behavior from transition totals. For the four row-body cases, retain both query sequences and both row orders, and observe whether the owner, content and each row are evaluated during an unchanged interval after the final clear has settled. Apply the same observation to binding clear and inactive dismissal, and to the combined `ch` lifecycle case along with its settled appearance readings. These are candidate observations, with no established oracle answer yet. Keep the existing probe ids and leave any case without three agreeing runs quarantined. The current public quarantine entries establish disagreement but contain no individual run values. The oracle follow-up must supply those values for the cases that remain quarantined.

The settled-interval recording proposed above cannot be installed under the existing ids. All seven public ids remain on the quarantine list, and ADR-0059 and ADR-0075 prohibit editing a quarantined probe in place. `tools/conform --discard` removes the source and quarantine entry, and a revised recording must then use a new name. This item's requirement to retain the ids and closed probe set prevents that repair. The listed probes therefore retain their original sources and quarantine entries.

A settled-only recording would first drive the run loop for 0.12 seconds after the final query change or dismissal, then clear the evaluation counters and drive it for another 0.12 seconds with no model assignment. It would record owner, content and each named row's evaluations during that second interval, including explicit zero counts for bodies that were never evaluated. The lifecycle case would also record appearances during that interval. The original queries and row orders would be preserved. No simulator result establishes these interval counts yet. The quarantine list records disagreement but the individual three-run recordings are unavailable in this worktree, so their values cannot be reported from the evidence on hand.
