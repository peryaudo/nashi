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
  `EnvironmentValues.isSearching` and `dismissSearch` (declared by [Searchable](Searchable.md), with the key and string prompt forms); `SearchUnavailableContent` and `ContentUnavailableView.search`.
- `RefreshAction` with `callAsFunction()`, and `EnvironmentValues.refresh`; so a probe cannot read whether `refreshable` set the environment value.
- `ToolbarItemGroup`, `ToolbarSpacer`, `toolbar(_:for:)`, `toolbarBackground`, `toolbarVisibility`, `toolbarRole`, and identified toolbars.
- Search on iPad and Mac, in a `NavigationSplitView`, and the search tab of a `TabView`.

## Open after review

The navigation list has resting material regions with image views, but their material drawing is absent. Geometry at other screen sizes and in a scrolled state is open, as are the font-dependent title and placeholder widths. The long-list launch in `docs/first-app-trees.md` records an upper image frame of (-120, -166, 642, 332) while the resting two-row goldens have a hidden zero-sized upper image. The implementation infers that the upper image is sized when the list overflows. The criterion has yet to be independently observed. The existing [NavigationStack gaps](NavigationStack.md) describe the navigation title font and list snapshot differences.

## UIKit control inspection

- The UIKit controls support the resting inspection members (see "UIKit types of the probes" in the [memo](../../spec/SwiftUI/SearchableField.md)). The oracle records for `searchable_uikit_default` and
  `searchable_uikit_prompt` zero search bars and one search text field at (33, 803, 336, 38) with empty text and the placeholders "Search" and "Find"; for
  `refreshable_uikit_list` one control at (0, 116, 402, 60) attached to one scroll view; for `refreshable_uikit_fixed` none of either.
- Not declared, because they name types Nashi lacks: of `UISearchBar`, `delegate` with `UISearchBarDelegate`, `inputAssistantItem`, `inputAccessoryView`, the members that
  take `UIControl.State`, `UIOffset` or `UISearchBar.Icon` (icon images and position adjustments, the search field background image and its adjustments, the scope
  bar button images, dividers and title attributes) and `UILookToDictateCapable`; of `UISearchTextField`, `tokens`, `insertToken(_:at:)`, `removeToken(at:)`,
  `tokens(in:)`, `positionOfToken(at:)`, `replaceTextualPortion(of:with:at:)`, `textualRange`, `searchSuggestions`, `UISearchTextFieldDelegate` and
  `UISearchTextFieldPasteItem`.
- `UISearchBar` and `UISearchTextField` members other than the ones the at-rest walks read stay `nashiUnimplemented`; `UIRefreshControl`'s refresh methods and title
  belong to the pull gesture, which is out of this area.

## Drawing

- The placeholder is drawn in the darkest color the oracle records for it, (113, 113, 115), in the light style, with the label's font. Its
  position is not observed, and its dark color, `UIColor.secondaryLabel`, is not observed. A prompt wider than the field is cut off and
  gets no ellipsis.
- The color and position of a drawn query are not observed: it is drawn in `UIColor.label` with the label's font.
- The field's capsule is one color, (251, 251, 255) in the light appearance, with the bar's one simple
  [shadow and rim](../../spec/SwiftUI/NavigationStack.md#the-shadow-and-the-rim): the dependence on the backdrop belongs to the material
  and is not drawn (PROMPT.md §8, L5). The dark appearance is not observed
  ([Appearance](Appearance.md#the-dark-style)).
- The magnifier, the clear mark and the close mark are icons of Material Symbols (PROMPT.md §2.2 item 10), not Apple's symbols; their
  drawings are compared with no observation. The magnifier is repainted when the field is laid out again; a tint assigned to
  its image view without that stays unpainted until then.

## Public probe differences

The area run after the must-fix corrections reported 5/23 passing, 18 failing, and no traps. All reported differences are now the navigation title font measurements below. `compile_refreshable`, `compile_searchable`, `compile_toolbar_empty`, `searchable_outside`, and `searchable_untitled` pass. The four UIKit inspection cases compile and run; their reported differences are in the structural snapshot. The control and attachment counts, frames, search text and placeholders are as described above. The mounted cases report no differences in their content, bar or row geometry, binding writes, refresh calls or body evaluations. The refresh status label now has view alpha 0 and layer opacity 1, and the idle flag case now delivers the recorded zero preference.

The navigation title uses the target's substitute system font. Its large title width is 77.666667 points versus 74.333333 in the oracle, and its inline title is 39 versus 37. All eighteen failing cases report the large title width difference. The cases are grouped below.

| Probes | Oracle content frame | Reported differences |
|---|---|---|
| `unmodified_list`, `toolbar_empty_builder`, `toolbar_empty_view`, `toolbar_counted_empty` | (0, 168, 402, 672) | Navigation title widths as above. |
| `refreshable_titled`, `refreshable_uikit_list` | (0, 168, 402, 672) | Navigation title widths as above. |
| `searchable_titled`, `searchable_automatic`, `searchable_prompt`, `searchable_stack`, `searchable_uikit_default`, `searchable_uikit_prompt` | (0, 168, 402, 620) | Navigation title widths as above. The search material and image view frames, scroll indicator and search icon are now represented in the public projection. |
| `first_screen_chain`, `first_screen_reordered` | (0, 168, 402, 620) | Navigation title widths as above. |
| `searchable_fixed` | (141, 463, 120, 30) | Navigation title widths as above. |
| `refreshable_fixed`, `refreshable_uikit_fixed` | (141, 489, 120, 30) | Navigation title widths as above. |
| `refreshable_idle_flag` | Preference record (0, 0, 0, 0) | Navigation title widths as above. The last-value preference now records zero on both platforms, and the oracle records one idle control with `isRefreshing == false`, zero refresh calls and one body evaluation. No difference in those records is reported. |

These are differences reported by the judge, which prints a bounded number of diagnostics per failed case. The material views have the resting frames and order supported by the public observations, while the actual glass drawing is still missing. The first-app long-list upper image visibility rule and the initial scroll indicator sizing with other list heights remain open as described in the [memo](../../spec/SwiftUI/SearchableField.md).

### Where the differing widths belong

The width that most public probes differ in, 74.333333 points on the oracle against 77.666667 on the
target, is the width of the large navigation title, the text `"Root"` that each probe passes to
`navigationTitle(_:)`, drawn by the system in its own large-title style (memo line on `unmodified_list`:
frame (16, 119.666667, 74.333333, 40.666667)). The one probe whose difference is 20.666667 against 20.0,
`searchable_prompt`, differs in the height of the inline title label of the same text in the bar
(golden: a `UILabel` 37 by 20.666667, alpha 0 at rest under its 37.333333 by 20.666667 container).
Both views size themselves to text in the system font, and the probes set no font for that text.
Under PROMPT.md §7.3 a strict layout probe names a test font, and system-font text is probed under
`SwiftUI/SystemFont`. This is therefore a probe finding for the probe author, not a target defect of
this area: the title the probe places should take an explicitly named test font, and whatever must
stay in the system font (the field's own prompt and placeholder, the bar's title style) should be
probed under `SwiftUI/SystemFont`, with every golden re-recorded by the oracle. Until that is done,
these differences are open here, with the oracle and target values given above.

### UIKit declaration probes outside the target areas

The standalone filters `UIKit/UISearchBar`, `UIKit/UIRefreshControl`, `UIKit/UISearchTextField`, and `UIKit/UITextField` each reported `no such module 'UIKit'` at the probe's import. These areas are outside `TARGET_AREAS.txt` as required by the item. The six affected recorded probes are `UIKit/UISearchBar/Style_raw_values`, `UIKit/UISearchBar/compile_UISearchBar`, `UIKit/UISearchBar/compile_UISearchBar_Style`, `UIKit/UIRefreshControl/compile_UIRefreshControl`, `UIKit/UISearchTextField/compile_UISearchTextField`, and `UIKit/UITextField/compile_UITextField_placeholder`. The module itself builds, and the SwiftUI area builds and runs the UIKit walks. Verification of the six standalone probes against a judge build that includes UIKit is open.

### Revised probe results

The strict cases now collect public search and refresh control frames alongside the existing geometry and counters, with a named test font for the supplied prompt and root environment. After recording fresh oracle goldens, the judge reports 23/23 passing in `SwiftUI/SearchableField`. The full snapshots are retained in `SwiftUI/SystemFont` to accommodate the system-rendered title, prompt, and labels. The judge reports 17/38 passing there, including `resting_searchable_untitled`. The eighteen remaining resting snapshot failures have the title-width differences described above:

- `resting_unmodified_list`, `resting_toolbar_empty_builder`, `resting_toolbar_empty_view`, `resting_toolbar_counted_empty`
- `resting_refreshable_titled`, `resting_refreshable_uikit_list`, `resting_refreshable_fixed`, `resting_refreshable_uikit_fixed`, `resting_refreshable_idle_flag`
- `resting_searchable_titled`, `resting_searchable_automatic`, `resting_searchable_prompt`, `resting_searchable_stack`, `resting_searchable_uikit_default`, `resting_searchable_uikit_prompt`, `resting_searchable_fixed`
- `resting_first_screen_chain`, `resting_first_screen_reordered`

The remaining three SystemFont failures predate these resting snapshots and are recorded in [SystemFont.md](SystemFont.md).

## The first app's launch: the magnifier

Under the UI test runner the image shrinks when the accessibility client arrives under the presented field, shown by the recordings of
`Tests/LaunchOrderApp` ([memo](../../spec/SwiftUI/SearchableField.md#the-launch-of-a-list-that-is-loaded-written-and-then-queried)), and the target
follows it. With that rule, `tools/clone-apps clean-architecture-swiftui && tools/app-scenario clean-architecture-swiftui --steps 0` exits 0 and
prints `launch: PASS` (twelve times in a row from the item worktree on a loaded machine, 2026-12-22,
with the recording that holds `waitHeldAtFirstReading` true).

- A plain `nashi tree` brings the target's client with a reading that finds the screen as the one before left it. In the
  recordings the test runner's client arrived about 1.1 to 1.2 seconds after the app first read the value, during a load too
  (`Tests/ClientArrivesApp`,
  [memo](../../spec/SwiftUI/SearchableField.md#the-launch-of-a-list-that-is-loaded-written-and-then-queried)); the target has no such
  time. `tools/app-scenario` does not use that rule: it brings the client in the order the launch step's
  `waitHeldAtFirstReading` records, so how long the app loads on the machine does not decide the image there
  ([oracle/README.md](../../../oracle/README.md), "Linux replay").
- Both oracle logs read `accessibilityEnabled` a second time when the list replaces the progress view; the target keeps the view behind the content
  and reads it once.

The `arriving_search_seen_button_then_*` probes of the memo's "A change under a presented field" read the image up to 0.2 seconds after the screen has settled following the change. A reading about 2 seconds after the change is also
open, not verified against the oracle: a probe finishes within one second (PROMPT.md R19). So a size change that comes about a second after
the field is first read, as in the scenario log, can be missed by these probes.

A change under a presented field with no toolbar button on the screen is not probed; the target keeps the larger image there.

- Review finding open, not verified against the oracle: `Sources/UIKit/SessionSnapshot.swift`:11: When the accessibility client arrives in an app whose screen keeps changing between reads, or in a session that never reads the tree: on the target `EnvironmentValues.accessibilityEnabled` stays false there.

**Not verified against the oracle.** This describes a recording without the runner, written before the target followed the client's arrival.
It would take one app with a searchable list and that toolbar button, its condition true before the list arrives, launched once standalone
and once by the test runner, and in each would read the image's bounds for at least two seconds after the field appears, logging when the
first accessibility snapshot is taken if the app or the runner can observe it. It would show whether the image goes from 20.666667 by
19.333333 to 20.333333 by 18.666667 without the runner, and which event the change follows. It needs a new oracle request.
