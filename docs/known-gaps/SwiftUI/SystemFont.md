<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/SystemFont

The three SystemFont caret probes build and reach their geometry comparisons.
They report a difference in the horizontal advance of the inserted run, which
the target measures with the substitute system font it draws.

| Public probe | Recorded end caret x | Target end caret x | Recorded accessory x | Target accessory x |
|---|---:|---:|---:|---:|
| `editing_caret_borderless_20` | 48⅔ | 50 | 49.5 | 51 |
| `editing_caret_rounded_20` | 48⅔ | 50 | 56.5 | 58 |
| `editing_caret_rounded_neighbors` (19 points) | 46⅔ | 47⅔ | 54.5 | 55.5 |

The three probes insert the same text. Caret offsets across runs of different
glyphs and lengths, including at intermediate positions, could distinguish a
spacing rule from differences in the glyph advances of the two fonts. See also
[Editing views](TextFields.md#editing-views).

System-font probes accompany [SwiftUI/Text](Text.md). The refreshed probe set establishes the environment alignment values, empty text height, and public font and Text equality. The target agrees with these observations. The updated mixed-neighbor spacing also passes. The earlier target run covered 19 probes and reported 16 passing. The NavigationView item adds 13 title snapshots, all failing on font metrics in the latest 16/32 run. See [NavigationView](NavigationView.md) for their names and measured differences. All five segmented picker ideal-size probes pass within the system-font tolerance. The three remaining failures are described below.

- `bold_styles`: each of the refreshed oracle and target `Font` and `Text` equality comparisons distinguishes the emphasis and explicit weight values. The bold caption2 sample still measures 41.666667 points on the oracle and 39.333333 on the target. The two system weights use the same configured bold face, and its glyph widths differ from the oracle font. The exact rendered weight cannot be independently identified by the public APIs in scope.
- `unknown_face_comparison`: the oracle records widths 41, 68 and 108.666667 at 12, 20 and 32 points, with width comparisons to different system weights varying by size. The target uses the configured system fallback, whose regular-through-medium weights share a face. For example, the oracle records false for the comparison with medium at 12 and regular at 20, while the target records true. The comparisons do not uniquely identify the oracle fallback face, and its precise metrics remain open.

- `list_section_titles`: the oracle records an explicit Text header width of 94 points, while the target, which draws the header in its headline font, records 95.333333. The remaining frame coordinates, row body counts and scroll geometry agree. The width depends on the configured system font metrics, which still differ from the oracle.

The preceding SearchableField run also includes nineteen resting search, toolbar and refresh snapshots. `resting_searchable_untitled` passes and eighteen titled snapshots retain the large and inline navigation title width discrepancies. Their names, expected and actual measurements are recorded in [SearchableField.md](SearchableField.md#revised-probe-results). The judge reports 17/38 passing overall.

The Searchable review adds the transition snapshots listed in [Searchable.md](Searchable.md#public-probe-differences). The final SystemFont judge reports 17/68 passing, 49 failures and 2 quarantined. The untitled resting search snapshot still passes; the titled transitions retain the system-font title width differences, and the appearance transition also records the preference-delivery difference detailed there.

## Quarantined search transitions

Before the settled-state follow-up, public quarantine comprised the following seven recordings. Exact counts remain nonrepeatable under §7.2, including after independently recording appearances and adding a further settling interval:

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

Before this follow-up, all seven public probes listed above were recorded in `conformance/quarantine.txt` with the reason `oracle: 3 runs did not agree`. Source inspection shows that each count recording uses cumulative evaluations from window creation. A further run-loop interval in the two probes that already have a `settled` capture does not reset those counters, so variation from earlier evaluations remains in the final reading.

The seven listed public recordings vary on the simulator itself. Their transition totals have no repeatable oracle answer. The four independent appearance recordings already establish the returning-row behavior for both queries and both row orders. The binding-clear and inactive-dismissal field-state recordings establish the final empty query and field text, with inactive owner and child readings after dismissal.

One distinct unanswered observation is whether any body evaluations occur in an unchanged interval after the final clear or dismissal has settled. Under ADR-0075, six quarantined count recordings were discarded with `tools/conform --discard` and replaced once under names ending in `settled_body_evaluations`. The new probes preserve the original setup, queries and row orders, including the binding-clear setup without an appearance callback and the inactive dismissal setup. After each assignment or dismissal, the probes lay out the window and drive the run loop for 0.12 seconds. After the final settling interval they clear the evaluation counters, lay out and drive the run loop for another 0.12 seconds without a model assignment, then record a Boolean for the owner, content and every named row. Each key explicitly records false when that body did not evaluate during the second interval.

`search_transition_clear_ch_row_lifecycle` was quarantined under §7.2 because its cumulative body and appearance totals varied on the simulator itself. A later oracle request agreed across its three runs, which does not show the totals to be repeatable, and the oracle refuses a golden for a quarantined id, so the probe is discarded (ADR-0075) and its totals are no longer asked for. The distinct settled-state question for its setup is covered by `search_transition_clear_ch_row_settled_body_evaluations`. The returning-row appearance question already has a repeatable golden in `search_transition_clear_ch_row_appearances`. The six discarded transition-total recordings likewise varied on the simulator and cannot establish exact transition evaluation counts. No new probe records those totals.

The oracle produced goldens for all six settled-state replacements:

- `search_transition_clear_ap_reordered_row_settled_body_evaluations`
- `search_transition_clear_ap_row_settled_body_evaluations`
- `search_transition_clear_binding_settled_body_evaluations`
- `search_transition_clear_ch_reordered_row_settled_body_evaluations`
- `search_transition_clear_ch_row_settled_body_evaluations`
- `search_transition_dismiss_inactive_settled_body_evaluations`

Each records false for the owner, content, Apple, Apricot, Banana and Cherry during the second 0.12-second interval. These observations establish quiescence for the tested sequences after settling. They leave the cumulative transition evaluation counts unspecified.

The follow-up SystemFont judge reports 33/85 passing, 51 failures and one quarantined. This is six more passes than the preceding judge with the same number of failures. The existing implementation already exhibits the settled-state behavior. The earlier system-font metric and preference-delivery differences remain as recorded above and in the linked area memos.

## First-screen hierarchy replay

The seven first-screen hierarchy probes `first_screen_links_full_chain`,
`first_screen_links_empty_toolbar`, `first_screen_links_refresh_first`,
`first_screen_links_toolbar_before_refresh`, `first_screen_links_without_refresh`,
`first_screen_links_without_search`, and `first_screen_links_without_toolbar`
now compile with explicit UIColor components and have fresh oracle recordings.
The initial 90-probe target run reaches navigation title widths in all seven
and reports differences there. The former `first_screen_links_combined`
was discarded through quarantine and replaced by `first_screen_links_full_chain`.

The other failures in that run retain the earlier font differences described
above (`bold_styles`, `unknown_face_comparison`, `list_section_titles`) and
in the linked area memos:

- `navigation_view_fixed_flag_content`, `navigation_view_fixed_flag_default`,
  `navigation_view_inner_style`, `navigation_view_item_resize`,
  `navigation_view_stack_flag_default`, `navigation_view_stack_flag_explicit_style`,
  `navigation_view_title_change_default`, `navigation_view_title_change_styled`,
  `navigation_view_titled_default`, `navigation_view_titled_explicit_style`,
  `navigation_view_titled_stack_style`, `navigation_view_untitled_default`,
  `navigation_view_untitled_fixed`.
- `resting_first_screen_chain`, `resting_first_screen_reordered`,
  `resting_refreshable_fixed`, `resting_refreshable_idle_flag`,
  `resting_refreshable_titled`, `resting_refreshable_uikit_fixed`,
  `resting_refreshable_uikit_list`, `resting_searchable_automatic`,
  `resting_searchable_fixed`, `resting_searchable_prompt`,
  `resting_searchable_stack`, `resting_searchable_titled`,
  `resting_searchable_uikit_default`, `resting_searchable_uikit_prompt`,
  `resting_toolbar_counted_empty`, `resting_toolbar_empty_builder`,
  `resting_toolbar_empty_view`, `resting_unmodified_list`.

The expanded first-screen probe set reports 18/90 passing and 72 failures
after the Group frame and padding change. `navigation_title_width_pair_fi`
passes. The seven linked-list probes and the 34 earlier font failures listed
above remain, with these additional failing probes:

- `conditional_stack_safe_area_fallback_ignored`,
  `conditional_stack_safe_area_fallback_respected`,
  `conditional_stack_safe_area_list_ignored`,
  `conditional_stack_safe_area_list_respected`: the first reported differences
  are title frames after matching the content and bar geometry.
- `control_overlay_hidden_natural`, `control_overlay_hidden_preference`,
  `control_overlay_visible_natural`, `control_overlay_visible_preference`:
  label width and preference-derived geometry differences remain.
- `list_upper_material_eight_medium_links`, `list_upper_material_eight_medium_plain`,
  `list_upper_material_eight_short_links`, `list_upper_material_eight_tall_links`,
  `list_upper_material_eight_tall_plain`, `list_upper_material_many_short_links`,
  `list_upper_material_many_short_plain`, `list_upper_material_short_links`,
  `list_upper_material_short_plain`, `list_upper_material_tall_links`:
  the material visibility condition is unsettled and title frames differ.
- `navigation_title_width_ascii`, `navigation_title_width_countries`,
  `navigation_title_width_digits`, `navigation_title_width_mixed`,
  `navigation_title_width_narrow`, `navigation_title_width_pair_to`,
  `navigation_title_width_pairs`, `navigation_title_width_pairs_part2`,
  `navigation_title_width_pairs_part3`, `navigation_title_width_pairs_part4`,
  `navigation_title_width_pairs_part5`, `navigation_title_width_wide`,
  `navigation_title_width_words`: the substitute face gives different advances
  and rounded title widths. The recorded pair subset is insufficient for a
  general printable-ASCII pair model.

The four new `navigation_title_accessibility_expanded`,
`navigation_title_accessibility_expanded_offset_window`,
`navigation_title_accessibility_inline`, and
`navigation_title_accessibility_inline_offset_window` probes require the
public UIKit accessibility properties and `UIAccessibilityTraits`, which
are absent from the target inventory. All four oracle recordings report
inactive accessibility elements with nil labels and values, zero traits and
zero accessibility frames. The app scenario records active title headers;
the activation and frame rules in that context remain open. See
[SessionRequests](../../spec/NashiHost/SessionRequests.md).
The latest target judge reports 18/94 passing, with these four probes
failing at compilation and the earlier 72 failures retained.

- `navigation_title_accessibility_expanded`,
  `navigation_title_accessibility_inline`,
  `navigation_title_accessibility_expanded_offset_window`, and
  `navigation_title_accessibility_inline_offset_window` await UIKit's public
  accessibility API, including `UIAccessibilityTraits` and UILabel's element
  flag, label, value, traits and frame properties. The local judge of the
  inline case printed `build_error` for the absent members. The public
  probes are retained for oracle recordings and target implementation.

After rebasing, the area judge reports 34/128 PASS, 93 FAIL and one
quarantined. The four title accessibility probes now compile. The expanded
cases report the existing title width and origin differences, and both
inline cases report the missing back-indicator descendants described in
[NavigationStack](NavigationStack.md#pushed-screen-structure-and-retained-bar-labels).
The linked-list probes now compile too. The seven failing ids are
`first_screen_links_empty_toolbar`, `first_screen_links_full_chain`,
`first_screen_links_refresh_first`, `first_screen_links_toolbar_before_refresh`,
`first_screen_links_without_refresh`, `first_screen_links_without_search`,
and `first_screen_links_without_toolbar`. They report title geometry and,
for the full chain, refresh first, toolbar before refresh, without refresh
and without search, upper material image differences (alpha 0 instead of
0.01 and width 0 instead of 642). The remaining named title-width, conditional
safe-area, overlay, material, navigation-view and resting snapshots above
still fail. The search-transition failures are
`search_transition_batched_binding`, `search_transition_binding_update`,
`search_transition_clear_binding_structure`, `search_transition_dismiss_empty`,
`search_transition_dismiss_inactive_structure`, `search_transition_dismiss_search_only`,
`search_transition_equal_binding`, `search_transition_initial_binding`,
`search_transition_is_searching_only`, `search_transition_key_clear_prompt`,
`search_transition_key_empty_prompt`, `search_transition_key_prompt`,
`search_transition_search_environment`, `search_transition_state_on_appear`,
`search_transition_string_clear_prompt`, `search_transition_string_empty_prompt`,
and `search_transition_string_prompt`, with the font and preference-delivery
differences described in [Searchable](Searchable.md#public-probe-differences).
`bold_styles`, `list_section_titles` and `unknown_face_comparison` also
retain their recorded differences.

## Open first-screen title metrics

The recorded expanded title is 155.333333 points wide and the target measures
159 points. The `navigation_title_width_*` goldens establish the single
advances of all 95 printable ASCII characters and 676 of their 9,025 ordered
pairs in both actual title fonts. A general pair-width model still requires
the remaining ordered pairs, and independent longer strings to distinguish
pair adjustment from context-dependent shaping. Measure unrounded advances
through `NSString.size(withAttributes:)` using the actual mounted inline and
expanded title label fonts, as well as screen-rounded frames and point sizes.
The existing long-string and pair observations do not establish that title
width rule for all inputs. See [NavigationStack](../../spec/SwiftUI/NavigationStack.md).

## Search field arriving after presentation

- An empty list that gets its rows after a button was seen before it is verified by five probes, which have goldens
  and pass on the target: `arriving_search_seen_button_empty_list_field`,
  `arriving_search_seen_button_later_rows_field`, `arriving_search_seen_button_empty_list_material`,
  `arriving_search_seen_button_later_rows_material` and `arriving_search_seen_button_order_of_appearance`. They replace
  `arriving_search_empty_list_after_seen_button`, one probe of the same setup on which three oracle runs did not agree
  (discarded, ADR-0075). The replacements split its records by family and wait longer before each reading; which record
  varied, and whether the wait or the split settled it, is not known. With them the area judge reports 64/158 passing,
  93 failing and one quarantined (`search_transition_clear_ch_row_lifecycle`).
- `arriving_search_inline_list` and `arriving_search_mounted_inline` do not build: the target declares neither
  `navigationBarTitleDisplayMode(_:)` nor its `NavigationBarItem.TitleDisplayMode`, which belong to another area.
- Review finding open, not verified against the oracle: `conformance/probes/SwiftUI/SystemFont/arriving_search_seen_button_empty_list_material.swift`:63: The bounds and window-coordinate frames of the image views outside the search field are not recorded for an empty searchable List that replaces a ProgressView after a conditional toolbar button was seen, neither while the list is empty nor after its rows arrive.

## The toolbar button's drawing

- `toolbar_long_button_drawing` does not build: the target declares no `Button.init(_:action:)` with a title string. It also records the
  frames of the system's private bar views and the pixels of a material and its shadow, which the target draws only in a simple form
  (see [NavigationStack](NavigationStack.md)).
- `toolbar_short_button_drawing` and `search_prompt_drawing` were quarantined (three oracle runs did not agree) and are discarded
  (ADR-0075). Which record varied is not known. Their replacements record one family each and all have goldens, so both quarantine lines
  are cleared. The drawn outline of the button's shape, its shadow and rim pixels, and the prompt's full pixel row are no longer asked for.
  `toolbar_letter_button_grouped_fill` passes on the target. The other four fail:
  - `toolbar_letter_button_layout`: the bar has 27 views over the list and 29 over the color, the system's private views; the target has 9 and 10.
  - `toolbar_letter_button_painted_fill`: over (33, 105, 196) the oracle's shape is (186, 239, 255); the target draws (251, 251, 255) over
    any backdrop. The material is not drawn (PROMPT.md §8, L5).
  - `search_prompt_field_layout`: the label is at x 74.333333, 125.666667 wide, on the oracle and at x 75, 124 wide, on the target, whose
    font is a substitute. The field, the texts and the label's color agree.
  - `search_prompt_inked_box`: the same label frame difference, and the drawn pixels run from (75.333333, 815.666667) to (199.333333,
    831.333333) on the oracle and from (75.666667, 815.666667) to (198.333333, 832) on the target.
  With these five the area judge reports 72/173 public probes passing, 99 failing and 2 quarantined.
- The prompt label's box is not repeatable across oracle requests, so `search_prompt_inked_box` does not yet record only what does not
  vary. Its first golden gave ink from (75.666667, 815.666667) to (203, 831.333333), its second, after the probe also recorded the frames,
  from (75.333333, 815.666667) to (199.333333, 831.333333). The probe scans only inside the label's box, and the box now recorded ends at
  x 200, so the first run scanned a different box. The three runs inside each request agreed, so §7.2 did not quarantine the probe. The
  cause is not known and no record of one request shows it. The values of `inkBounds` and `labelFrame` here, and of `labelFrames` in
  `search_prompt_field_layout`, are each one request's observation and may change on the next.
- `lone_text_button_points` was quarantined (§7.2) because three runs of the simulator did not agree on its records. A later
  request's three runs agreed, and the oracle refuses a golden for a quarantined id, so it is discarded (ADR-0075) and its source is
  asked again, unchanged but for the name, as `lone_text_button_resampled`, which has a golden: (251, 251, 255) at `besideText`,
  `leadingInside` and `trailingInside`, (236, 236, 240) at `leadingOutside` and `trailingOutside`, and black at `textDarkest`.
  The probe draws the window of a screen over a grouped list whose only toolbar item is
  `Button(action: {}, label: { Text("Allow Push") })`, and samples at y 84: `besideText` at x 277, `leadingInside` at 273,
  `leadingOutside` at 268, `trailingInside` at 383.666667 and `trailingOutside` at 388.666667, with `textDarkest`, the darkest
  pixel of the box 87.333333 by 20 at (284.666667, 74). Which record varied is not known. These steady probes, each with a golden,
  also record the button's shape:
  - `toolbar_long_button_drawing` takes the same title, through `Button("Allow Push") {}`, over the grouped list and over a painted
    background: the bar's views (the shape's are 115.333333 by 44 at (270.666667, 62), with a corner radius of 22 on one), the
    outline of what the item changes, and full pixel lines, among them the row at y 84, which crosses all five sample positions and the
    text. It does not build on the target, which declares no `Button.init(_:action:)` with a title string.
  - `lone_narrow_button_points` takes `Button(action:label:)` with `Text("I")`, and records points inside and outside the shape at y 84.
  - `toolbar_letter_button_layout`, `toolbar_letter_button_grouped_fill` and `toolbar_letter_button_painted_fill` take
    `Text("A")`, and record the bar's views and the shape's fill over the grouped list and a painted color.

  - `lone_narrow_button_surround` takes the same item as `lone_narrow_button_points` and records points above the shape (x 364, y 60,
    56, 52), below it (x 364, y 108, 112, 118, 126, 136) and beside it (y 84, x 338, 332, 324, 312). It passes on the target.

  The last five record the shape of a short title, not of this one. See [NavigationStack](../../spec/SwiftUI/NavigationStack.md).
- `lone_text_button_resampled` fails on the target. `besideText` and `textDarkest` agree. At `leadingInside` the target gives the
  shadowed background (235, 235, 240) where the oracle records the shape's fill, and at `leadingOutside` its blue component
  is above the oracle's (236, 236, 240): the target's shape is not where the oracle's is. The judge prints only its first five
  differences, so the two trailing records are not reported here. The target's shape therefore starts right of x 273; its width and
  the width of its text were not measured. The area judge reports 72/180 public probes passing and 108 failing.
- `lone_narrow_button_points` passes: beside the shape the target draws one simple
  [shadow](../../spec/SwiftUI/NavigationStack.md#the-shadow-and-the-rim), which is not the material's.
- Review finding open, not verified against the oracle: `conformance/probes/SwiftUI/SystemFont/toolbar_letter_button_layout.swift`:67: A `ToolbarItem` holding `Button(_:action:)` with the title "A", as the only toolbar item: its bar layout and fill are recorded only for `Button(action:label:)` with a `Text("A")` label.

## Section header probes (M14)

The eight `list_header_*` probes fail on the target: `list_header_color_inset_grouped_dark`, `list_header_color_inset_grouped_light`, `list_header_color_plain_dark`,
`list_header_color_plain_light`, `list_header_font_inset_grouped`, `list_header_font_plain`, `list_header_settings_inset_grouped` and `list_header_settings_plain`, on widths, glyph boxes
and glyph extents of the replacement font; their color samples agree. See [List](List.md#section-header-text-and-styles-m14).

- Review finding open, not verified against the oracle: `Sources/UIKit/UILabel.swift`:127: `UILabel.textColor` of the label inside a searchable field's `UISearchTextField` while the field holds a non-empty query: the target reports `UIColor.label`.

## Discarded after disagreeing oracle runs

`search_transition_clear_ch_row_lifecycle`, `search_prompt_drawing`, `toolbar_short_button_drawing`, `lone_text_button_points`,
`return_mark_ink_default` and `sheet_close_capsule_points` were quarantined and are discarded with `tools/conform --discard`; where the
text above calls one of them quarantined, it is history. What the last two asked is asked again by `return_mark_dark_standing` and
`sheet_close_fill_settled`, which wait longer before reading; why the earlier runs disagreed is not known.

## The shapes behind the bar's buttons

- `sheet_close_fill_settled` fails on `shapeFrames` alone: the oracle's shape around `Close` is 75 wide at x 311, the target's 75.666667 at
  310.333333. The target's shape is 32 points wider than its own text, 16 a side as `lone_bar_*`
  ([Menus](../../spec/SwiftUI/Menus.md#oracle-answers), Q13) and [the rule](../../spec/SwiftUI/Toolbars.md#widths) record it. That leaves
  43 points of the oracle's 75 for the text in Apple's font, against 43.666667 for the text in the replacement font; no golden records the
  oracle's text width or font there.
- `paired_text_capsule_points` fails on `shapeFrames` alone: the oracle's shape around `Edit` and `Add` is 112 wide at x 274, the target's
  107.666667 at 278.333333, from the replacement font's text widths.
- `drawn_label_capsule_points` is quarantined (three oracle runs did not agree) and has no golden. Unit tests read the shapes around an image,
  a path 100 wide and a stack.
- The target declares no `Circle`, of the area `SwiftUI/Shapes`, so no shape around a circle label is read.
- Open for `SwiftUI/ControlIcons`: `return_mark_dark_standing` fails on the mark's color, (25, 25, 29) on the oracle and the tint on the target.
  `return_mark_ink_tinted`, which records the same under a tint, does not build for the missing `Color.RGBColorSpace`.

Open, not verified against the oracle. The item's probe set is closed and its probes and goldens are reused as they are, so none of these
is asked:

- The font of a text button's title. For `Button(action:label:)` with `Text(t)` as the only `ToolbarItem`, on a root screen and in a sheet,
  no golden records the widths of "Close", "Allow Push" and "Done" as `Text(t).font(.body.weight(w))` for regular, medium and semibold beside
  the label's frame. The target takes the 32 points around it that `lone_bar_*` and [the rule](../../spec/SwiftUI/Toolbars.md#widths) record
  for other titles.
- Two or more toolbar items. `paired_text_capsule_points` records one shape around `Edit` and `Add` from two `toolbar` modifiers.
  `several_item_capsule_points`, which asked for other titles and three buttons, was quarantined (three oracle runs did not agree) and is discarded
  without a golden; no probe asks for those, nor for a `ToolbarItemGroup`.
- Items that are not buttons. `nonbutton_item_capsule_points` is quarantined (three oracle runs did not agree), so the shape around a
  `NavigationLink`, a `Text` or a view, and its padding, are the target's own.
- An image label. Its padding is not verified: the one observation, an image 30 by 20 in a shape 44 wide, is from a golden since removed
  ([memo](../../spec/SwiftUI/NavigationStack.md#several-items-and-a-label-that-is-not-a-text)); the target pads an image by 6 to at least 44.
  Wider images are not recorded.

## The dark style (M10)

The answers are in [the Appearance memo](../../spec/SwiftUI/Appearance.md#dark-style-of-the-systems-parts-m10).

- Open, not verified against the oracle: the back button under `tint(.red)`; `View.tint(_:)` around a `NavigationStack` traps on
  the target. No probe asks it now.
- `dark_search_field_points` is quarantined: the oracle's runs did not agree.

## Discarded quarantined probes

The public probes `drawn_label_capsule_points`, `several_item_capsule_points`, `nonbutton_item_capsule_points` and
`dark_search_field_points`, named as quarantined above and in the memos, are discarded (ADR-0059, ADR-0075). None
had a golden. What they asked is given up.

## Font probes of SwiftUI/CustomFonts

Five `fonts_` probes fail on glyphs the setting's faces (Liberation Sans, regular and bold, upright and italic) lack:

- `fonts_nine_weights`: the weights share two faces, so `ultraLight`, `thin` and `black` are outside the tolerance.
- `fonts_fixed_digits_sized`: the face's digits are all of one width, so plain `111111` is wider than the oracle's.
- `fonts_fixed_digits_styles_and_orders`: `heavy` digits are as wide as regular ones.
- `fonts_italic_forms` and `fonts_italic_with_bold`: italic advances equal upright ones, so the sizes do not differ.

## Fonts of iOS asked for by name

`named_app_font_text_sizes`, `named_round_gothic_text_sizes`, `named_round_gothic_text_scaled` and
`named_round_gothic_text_styles` stay failing for the substitutes' widths; their heights match. The values are in
[the gaps of NamedSystemFonts](NamedSystemFonts.md).

## Font of a list's footer

`list_footer_default_font` (with [ListStyling](ListStyling.md)): the footer takes the recorded text style, but the frames and ink
boxes of its text, and of the rows beside it, differ in width by up to 2.67 points with the configured system font.

## Widths in the stack spacing probes

`stack_spacing_row_styles`, `stack_spacing_styles_large`, `stack_spacing_styles_lines` and `stack_spacing_lazy_styles` stay failing for the substitute
font's widths alone: every top, height and gap matches, and the differences are in x and width of the text, the stack
and, in the row, the neighbors. For `Ag` the oracle and target widths are: largeTitle 41 and 41.666667, title 33.666667
and 34.333333, title2 26.333333 and 27, title3 24 and 24.666667, headline 21.666667 and 22.666667.

## Large title over a scroll view

- `scroll_view_large_title_width`: the oracle records the large title label "Rows" 87 points wide over a horizontal
  `ScrollView`, the target 91. The label's origin and height agree (`SwiftUI/ScrollContainers/large_title_over_scroll_view`).
  The width depends on the configured system font's metrics.

## Line break probes

[TextLineBreaks](../../spec/SwiftUI/TextLineBreaks.md) lists these. The stand-in system font's
advances differ from the recorded ones by some points in Latin letters, spaces, brackets and marks,
so a width that decides a line falls elsewhere.

- `line_break_long_latin`: the oracle cuts `characteristically` after `characteristi` at its width;
  the target keeps `characteristic`. Widths differ by up to 6 points.
- `line_break_mixed_runs`: at about 39 points the oracle has `(第|二|期)|は来|週か`, the target
  `(第|二|期)は|来週|から`. Widths differ by up to 5 points.
- `line_break_lone_word`: the oracle fits `畑で 豆と 芋を` on a line that the target ends before
  `を`; spaces are narrower on the oracle.
- `line_break_two_marks`: the lines match; widths differ by up to 4 points.
- `line_break_marks_at_end`: the lines match; two sizes at an iteration mark differ by up to 1 point.
- `line_break_limit_three`: the oracle keeps one character more before or after the ellipsis on a
  cut Japanese line, as if it tightened the line (`は雲が赤く、星…` in 131 points, where the
  target has `は雲が赤く、…`), and draws a middle ellipsis that matches no explicit one. No rule for
  the tightening follows from the recordings; the target cuts without it.

A recording of the advances of these characters in the system font, and of cut Japanese lines at
steps of a third of a point, could settle them.

## Middle cut in the default font

`truncation_blanks_middle_default_font` fails on the replacement face's widths. The oracle records that only the remainder of 11 and 12 characters
is as wide as the middle-cut line (188.666667; that of 10 and 13 is 188.333333). On the target both are 189, within the width tolerance of
iOS, so the probe's list names both. The cut itself keeps no blank beside its ellipsis.
