<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/SearchableField

Spec memo for three modifiers as the first screen of the first app applies them to its list, at rest: `searchable(text:placement:prompt:)` with an empty text,
`refreshable(action:)` before any pull, and `toolbar(content:)` with a `ToolbarItem` whose content is empty. The stack, its bar and toolbar items in general are in
[NavigationStack](NavigationStack.md), the list in [List](List.md), evaluation in [ViewCore](ViewCore.md) and [Updates](Updates.md), the UIKit bar in
[UINavigationController](../UIKit/UINavigationController.md). Typing, the pull gesture, toolbar item content and the rest are in
[the gaps file](../../known-gaps/SwiftUI/SearchableField.md). The text that changes after the field is used belongs to the later area `SwiftUI/Searchable`.

## Scope

What must match: the structural snapshot, the global frames of bar, search field and content, and the `body` counts after each step, for views whose updates come to rest and
for ordinary sizes. The probe set closes after the second review round.

## Sources

Fetched 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [search] | S/view/searchable(text:placement:prompt:)-18a8f |
| [guide] | S/adding-a-search-interface-to-your-app |
| [SFP] [SFP.auto] [SFP.toolbar] | S/searchfieldplacement, S/searchfieldplacement/automatic, S/searchfieldplacement/toolbar |
| [refresh] | S/view/refreshable(action:) |
| [RA] [env.refresh] | S/refreshaction, S/environmentvalues/refresh |
| [toolbar] | S/view/toolbar(content:) |
| [TI] | S/toolbaritem, S/toolbaritem/init(placement:content:) (read for [NavigationStack](NavigationStack.md)) |
| [W25.323] | https://developer.apple.com/videos/play/wwdc2025/323/ ("Build a SwiftUI app with the new design", transcript and chapter notes) |
| [trees] | [docs/first-app-trees.md](../../first-app-trees.md), the oracle's recording of the first app's launch |

The pinned oracle is Xcode 26.3 with iOS 26.2; [W25.323] describes the design of that release.

## Documented behavior

### Search field

- D1. The modifier marks the view as searchable and so configures a search field. Its text is the binding, `placement` is a preference only, and `prompt` is a `Text` that
  guides the user [search].
- D2. A search field is meant for a view inside a `NavigationStack` or `NavigationSplitView`, or for the stack itself; the field then shows in the toolbar. Where exactly depends on the
  platform, on where the modifier stands, and on its configuration [guide].
- D3. With `automatic`, on iOS the field is in the toolbar [SFP.auto]. A placement that cannot be met falls back to the automatic rules [SFP] [guide].
- D4. With the design of iOS 26, a field in the toolbar of an iPhone stands at the bottom of the screen, on a glass surface of its own [W25.323]. Depending on the device size and
  the number of toolbar buttons the system may instead shrink it to a button [W25.323]. The older page of `toolbar` placement still describes a field under the bar that scrolling
  reveals [SFP.toolbar]; for the pinned release the oracle decides (S1).
- D5. Without a prompt the field shows "Search" as placeholder [guide].
- D6. What a searchable view shows outside any navigation container is not said.

### Refresh

- D7. `refreshable(action:)` stores a `RefreshAction` with the handler in the environment value `refresh`, which is `nil` by default [refresh] [env.refresh] [RA].
- D8. Views that see that value may offer a way to refresh. On iOS a `List` offers pull to refresh: dragging the top of the scrolled area down shows a progress indicator and runs the
  handler, and the indicator stays while the handler runs [refresh] [RA].
- D9. No page says that the handler runs at any other time. In particular nothing runs it when the view appears; the oracle confirms this at rest (R1).

### Toolbar

- D10. `toolbar(content:)` fills the toolbar or navigation bar with the items of a toolbar content builder; each view is wrapped in a `ToolbarItem` [toolbar] [TI].
- D11. What an item with empty content shows (an empty capsule, nothing, or a slot of some width) is not said.

## Recorded by earlier items

[trees] holds the launch of the first app on a screen of 402 by 874 points: a list in a navigation stack with a large title, `searchable(text:)`, `refreshable`, and a toolbar
item whose content is not empty. The recording gives frames and public class names only; which node is which is read from the frames and is an inference.

| Node | Frame | Class |
|---|---|---|
| the bar, as in [NavigationStack](NavigationStack.md) | 0, 62, 402, 106 | private |
| a region below the bar's upper part | 0, 116, 402, 60 | `UIView` |
| in it, a square centered on x 201 | 151, 96, 100, 100 | `UIView`, with a private child of 3.666667 by 10 at 199.333333, 131 |
| the container at the bottom of the screen | 0, 788, 402, 86 | private |
| the capsule of the field | 28, 798, 346, 48 | private |
| the field inside it | 33, 803, 336, 38 | private: 5 points inside the capsule on every side |
| the magnifier | 46, 812.333333, 20.333333, 18.666667 | `UIImageView` |
| the placeholder | 74.333333, 812, 53.333333, 20.333333 | private |
| the area for text | 74.333333, 803, 294.666667, 38 | private, with a caret-like child 0 by 21 at 74.333333, 812 |

So on that screen the field is at the bottom (D4), 28 points from both sides, its capsule ending 28 points above the bottom edge, while the bar keeps the height of a large title and the
first row starts at 168. The list still fills 0, 0, 402, 874. That the 60-point region with the 100-point square is the refresh control at rest is a guess from the frames; no
node is recorded as `UIRefreshControl`. Not shown there: an empty toolbar item, a stack without title, a view without `refreshable`, and anything inside the field's private nodes.

## Declarations

The SwiftUI entries below were declared already and have entries; the UIKit types the probes walk are added below.

| Entry | Area | Target |
|---|---|---|
| `View.searchable(text:placement:prompt:)` | `SwiftUI/View` | automatic placement at rest |
| `View.refreshable(action:)` | `SwiftUI/View` | handler retained at rest |
| `View.toolbar(content:)` | `SwiftUI/View` | implemented for [NavigationStack](NavigationStack.md) |
| `SearchFieldPlacement`, `.automatic`, its conformances | `SwiftUI/SearchFieldPlacement` (moved from `SwiftUI/Searchable` by [Searchable](Searchable.md)) | automatic placement implemented |
| `ToolbarItem.init(placement:content:)`, `ToolbarContentBuilder` | `SwiftUI/ToolbarItem`, `SwiftUI/ToolbarContentBuilder` | as [NavigationStack](NavigationStack.md) |

`ToolbarItem { }` needs the empty `ViewBuilder.buildBlock()`, which is declared and has its entry under `SwiftUI/ViewBuilder`. The other overloads of `searchable` (prompt as a key or a string, tokens, scopes,
`isPresented`), `RefreshAction` and `EnvironmentValues.refresh` have no declaration; see the gaps file. `SearchFieldPlacement` has more members than `automatic`, so its entries stay
under its own non-target area and this area adds no SwiftUI entries to `api-docs`.

### UIKit types of the probes

The UIKit walks (`searchable_uikit_*`, `refreshable_uikit_*`) name four UIKit members the target lacked. They are now declared with the signatures of their documentation pages,
each in the area that owns its type and outside `conformance/TARGET_AREAS.txt`, except `UIScrollView.refreshControl`, whose entry `UIKit/UIScrollView` already held. Members outside the at-rest scope have `nashiUnimplemented` bodies. Pages: <https://developer.apple.com/documentation/uikit/uirefreshcontrol>,
<https://developer.apple.com/documentation/uikit/uisearchbar>, <https://developer.apple.com/documentation/uikit/uisearchtextfield>,
<https://developer.apple.com/documentation/uikit/uiscrollview/refreshcontrol>, <https://developer.apple.com/documentation/uikit/uitextfield/placeholder>.

- `UIRefreshControl` (`UIKit/UIRefreshControl`, all documented members): a `UIControl` subclass, iOS 6. The documented plain initializer and `tintColor` come from
  `UIView` in Nashi and get no declaration of their own. Declared: `attributedTitle` (styled title, optional), `beginRefreshing()` (a refresh started from code),
  `endRefreshing()` (the refresh is over), `isRefreshing` (read-only flag: a refresh was triggered and is running).
- `UIScrollView.refreshControl` (`UIKit/UIScrollView`): optional, settable; the scroll view's refresh control, iOS 10.
- `UISearchBar` (`UIKit/UISearchBar`, members not whole): a `UIView` subclass. Initializers and `tintColor` are inherited. Declared: `placeholder`, `prompt`, `text`,
  `searchTextField` (read-only, iOS 13), `isEnabled` (iOS 16.4), `barTintColor`, `searchBarStyle` with the nested `Style` (`default`, `prominent`, `minimal`; raw type
  `UInt`, raw values recorded by the oracle below), `isTranslucent`, `barStyle`, the bookmark, cancel and search-results button flags with `setShowsCancelButton(_:animated:)`, the
  background image property and its per-position, per-metrics getter and setter, the scope titles, selected index, `showsScopeBar`, `setShowsScope(_:animated:)`,
  `scopeBarBackgroundImage`, and `isLookToDictateEnabled` (iOS 17). Left out are the members that name types Nashi lacks; see the gaps file.
- `UISearchTextField` (`UIKit/UISearchTextField`, members not whole): a `UITextField` subclass, iOS 13. Declared: `allowsDeletingTokens`, `allowsCopyingTokens`,
  `tokenBackgroundColor`. The token and suggestion members are left out; see the gaps file. `text` and `placeholder` are those of `UITextField`.
- `UITextField.placeholder` (`UIKit/UITextField`): optional string shown while the field has no other text.

What the at-rest cases need of these, from the goldens cited under "Oracle answers" (S8, R3–R4):

- With `searchable` in a titled stack the tree holds one `UISearchTextField` and no `UISearchBar`; the field's frame, `text` and `placeholder` are those S8 cites.
  So the search capsule of the target must be an instance of `UISearchTextField`, with `UITextField.placeholder` and the text explicitly installed by the hosting field readable. The default and nil-reset behavior of ordinary `UITextField.text` remain unimplemented (see [KeyboardNotifications](../UIKit/KeyboardNotifications.md)).
- With `refreshable` on the list the tree holds one `UIRefreshControl`, and exactly one scroll view returns it from `refreshControl`, at the frame R3 cites; with
  `refreshable` on a fixed-size view neither exists. So `UIScrollView.refreshControl` must be readable, and the refresh region of the target must be that control.
- Unspecified: confirm with a probe — `isRefreshing` of that control at rest: `false` (as the documentation's meaning implies with no refresh triggered) or `true`.
  The oracle golden for `refreshable_idle_flag` records `[false]`: one control whose `isRefreshing` is false at rest. It also records a zero `listFrame` preference. In accordance with ViewCore D21, the implementation reduces preferences from a list background with the list's default for any key the list itself does not supply. The last-value reducer in this case then returns zero; the collecting keys in the other mounted cases leave their collected values unchanged when reduced with the empty default. The golden records the final value, without the reduction calls or intermediate deliveries.
- Unspecified: confirm with a probe — the raw values of `UISearchBar.Style` cases: `0, 1, 2` in declaration order, or other. `UIKit/UISearchBar/Style_raw_values` records `0`, `1`, and `2`, respectively.

## How to observe

- Mount as [NavigationStack](NavigationStack.md) says: a hosting controller that is the root of a visible window of the screen's size, a `NavigationStack` with a titled `List`
  of two fixed-height rows (or a fixed-size color where a non-scrolling view is asked for), `GeometryReader`s in the backgrounds collected by a `PreferenceKey`, and `ProbeRunLoop`
  until no change comes, before each record.
- The text is a binding of the probe's own, `Binding(get:set:)`, that records each write. At rest no write is expected (S7).
- The refresh handler increments a counter in the probe's object; record the counter after rest. Do not drag.
- Reach UIKit by public API only, walking views with `as?`: count and frame of `UINavigationBar`, `UISearchBar`, `UISearchTextField`, `UIRefreshControl`, and `UIScrollView`s with
  a non-nil `refreshControl`. Of a found `UISearchTextField` record `text` and `placeholder`. None found is an answer too. Name no private class; read no bar button items.
- Read the glass and the frames of the private nodes only through the structural snapshot.
- Count the bodies of: the owner of the text state, the list's rows, the toolbar item's content (an empty builder has none to count, so a probe also uses a counted
  `EmptyView` wrapper), and the root's content.

## Oracle answers

The public goldens resolve the questions below for the pinned screen:

- S1–S2, S5–S7, S10: `searchable_titled`, `searchable_stack`, and `searchable_automatic` record the same bottom capsule (28, 798, 346, 48), bar (0, 62, 402, 106), content (0, 168, 402, 620), and content insets (168, 0, 86, 0). Compared with `unmodified_list`, the bottom inset grows by 52; rows stay at the same frames. Each body runs once, with zero binding writes. The pinned release places the field at the bottom, consistent with [W25.323] and different from the older toolbar placement description.
- S3: `searchable_untitled` records a 54-point bar at y 62, content (0, 116, 402, 672) and first row (32, 166, 338, 30).
- S4: `searchable_fixed` records the bottom field and fixed content (141, 463, 120, 30), centered in the region above the field.
- S8: `searchable_uikit_default` and `searchable_uikit_prompt` record zero `UISearchBar`s and one `UISearchTextField` at (33, 803, 336, 38), with empty text and placeholders "Search" and "Find", respectively.
- S9: `searchable_outside` records no field or navigation bar. Its list content is (0, 62, 402, 778) with bottom inset 34.
- R1–R2, R5: `refreshable_titled` records zero refresh calls, unchanged bar and row geometry and one evaluation of every body, like `unmodified_list`. The refresh region is present in the tree.
- R3–R4: `refreshable_uikit_list` records one control at (0, 116, 402, 60) and one attachment to a scroll view. `refreshable_uikit_fixed` records neither, with zero handler calls. `refreshable_fixed` records the content at (141, 489, 120, 30).
- T1–T3: `toolbar_empty_builder`, `toolbar_empty_view`, and `toolbar_counted_empty` record no item capsule, the same geometry as `unmodified_list`, and no evaluation of the counted item body.
- F1–F2: `first_screen_chain` and `first_screen_reordered` record the same content, bar and row frames as `searchable_titled`, zero refresh calls or binding writes, and one evaluation of each content body. Both trees contain a bottom search field and an inactive refresh region.

The public snapshot of `unmodified_list` includes the expanded 34-point title in the list's scrolling content, at (16, 119.666667, 74.333333, 40.666667), and the inline title in the navigation bar. The same placement is recorded in `searchable_titled` and `refreshable_titled`. The first of those also records a bottom material region beginning at y 733.2 and a search icon at (46, 812, 20.666667, 19.333333). The latter records the hidden refresh contents with a 100-point square at (151, 96, 100, 100) and a zero-height status label whose view alpha is 0 while its layer opacity is 1. The implementation initializes this internal label with faded content independently of the backing layer; a subsequent public alpha assignment uses the normal layer-backed behavior. The target uses its substitute navigation font, and material drawing and font-dependent measurements remain differences listed in the gaps file. In `searchable_titled`, the resting vertical indicator has frame (396, 739, 3, 46), ending three points above the content region's bottom. In `searchable_untitled` it has frame (396, 778, 3, 7). The implementation treats the 46-point length as the large title's 52-point collapse range less three-point margins. The upper material image is hidden and zero-sized in both of those goldens; the bottom image has frame (-120, 738, 642, 272). The long first-app list has an upper image frame (-120, -166, 642, 332). The implementation uses whether the list overflows its viewport to choose the upper image's resting geometry; that condition is inferred from the observations.

### Original questions

Each states the candidates a probe tells apart. Screen 402 by 874 unless the probe says otherwise.

### Search field at rest

- S1. A titled `List` in a `NavigationStack` with `searchable(text:)` and empty text: where the field is. Candidates: at the bottom, capsule 28, 798, 346, 48 as in [trees], with the bar at
  0, 62, 402, 106; under the large title in the bar, which then grows past 106; minimized to a button in the bar; absent.
- S2. The same with the modifier on the `NavigationStack` instead of on the list: the same frames as S1, or different.
- S3. The same without a title: does a bar appear (none in `untitled_flexible` of NavigationStack), and where the field is.
- S4. The same with a non-scrolling root (a fixed-size color): the field's place, and whether the content's region changes.
- S5. The content's global frame and the `safeAreaInsets.bottom` its `GeometryProxy` reads with the field present: 0, 0, 402, 874 and 34 as without a field, or an inset that
  includes the field's container (86 tall from 788).
- S6. `placement: .automatic` given explicitly versus omitted: the same snapshot, or not.
- S7. The text binding at rest: whether the field writes to it at mount (number of writes 0, or 1 with an empty string).
- S8. The `UIKit` walk: number of `UISearchBar` and `UISearchTextField` (0 or 1 each), frame of the text field against the private nodes of [trees], its `placeholder` ("Search" by D5,
  or nil) with no prompt, and with `prompt: Text("Find")`.
- S9. `searchable` on a view with no navigation container: a field at the bottom, at the top, or none.
- S10. `body` counts at rest with and without `searchable`: the same counts, or one more evaluation of the root's content or rows.

### Refresh at rest

- R1. A titled `List` in a stack with `refreshable`: the handler counter after rest is 0 (D9), or more.
- R2. The frames of bar and rows with and without `refreshable`: equal, or rows moved.
- R3. The `UIKit` walk: whether a `UIRefreshControl` exists before any pull (0 or 1), whether a scroll view has a non-nil `refreshControl`, and its frame; whether it is the
  0, 116, 402, 60 region of [trees].
- R4. `refreshable` on a non-scrolling view (a fixed-size color): no control and handler 0, or a control anyway.
- R5. `body` counts with and without `refreshable`: equal, or not.

### Empty toolbar item

- T1. A titled stack with `toolbar { ToolbarItem { } }`: whether the bar shows a capsule for the item (a node at the trailing side ending 16 points from the edge, as in [trees], and
  of which width), or nothing. The bar's frame: 0, 62, 402, 106 as without the toolbar, or other.
- T2. The structural snapshot with an empty item versus no `toolbar` at all: identical, or extra nodes in the bar.
- T3. `ToolbarItem { EmptyView() }` and a counted wrapper whose body is `EmptyView()` versus the empty builder: the same snapshot, and whether the wrapper's body is evaluated (0 or 1
  or more times).

### The first screen's chain

- F1. `List` with a title, `.searchable(text:)`, `.refreshable { }` and `.toolbar { ToolbarItem { } }` in that order in a stack: the frames of bar, field, content and rows, the
  handler count and the body counts at rest; whether they are those of S1, R1 and T1 combined.
- F2. The same chain in another order (toolbar first): the same snapshot, or not.

## The magnifier of a field that arrives late

The public `SwiftUI/SystemFont/arriving_search_*` goldens record the image inside the `UISearchTextField` as content changes under a titled
stack. A field that arrives with its list keeps frame (13, 9, 20.666667, 19.333333): `large_list`, `large_list_on_appear`, `after_list`,
`inline_list`, `list_refreshable`, `list_toolbar_item`, `list_value_links` and `list_after_progress`, as does one arriving with a
non-scrolling view (`large_fixed`) and one mounted first (`mounted_large`, `mounted_inline`). Its image changes to (13, 9.333333, 20.333333,
18.666667) once it is on screen and either a list replaces the content above it (`outside_modifier`, where `searchable` is outside that
content) or rows arrive in its empty list (`list_late_rows`, `list_all_features`). `search_transition_key_clear_prompt` records the same size
after a change of the query. The target follows both cases on a large-title root, the second for the first rows only.

A toolbar button that appears once the field is on screen also shrinks the image: `list_late_toolbar_button` and
`list_all_features_late_button` record the larger one before the button and (13, 9.333333, 20.333333, 18.666667) after it, while
`list_all_features_rows_present`, with the button from the start, keeps the larger one. The target follows this for the first button of a large-title root.

The `launch` step of `apps/clean-architecture-swiftui/recorded-trees.json` records the smaller image. The app shows its toolbar button from a
permission state that arrives on its own. On the target that state has arrived before the list does, so the app's field keeps the larger image
there, and the rule below gives the larger image for rows that arrive with the list too. An app of the same structure, recorded under
"The launch of a list that is loaded, written and then queried", shows that under the UI test runner the button also comes before the list, so
a button that appears after the field does not explain the recording there.

### A button seen before the list arrives

A conditional toolbar button that is on a large-title stack's screen before the searchable list replaces a progress view, or that arrives in
the same update, leaves the larger image (13, 9, 20.666667, 19.333333): `arriving_search_list_after_seen_button` and
`arriving_search_list_with_new_button`. A later change does shrink it ("A change under a presented field"), and rows that arrive later in that list still shrink it: `arriving_search_empty_list_with_new_button`
records the larger image with the list empty and (13, 9.333333, 20.333333, 18.666667) after the rows. So a button's arrival shrinks the image
only when the field is already presented. The target follows this.

The same holds when the button was seen before the list replaced the progress view: `arriving_search_seen_button_empty_list_field`
records the larger image with the list empty, and `arriving_search_seen_button_later_rows_field` records (13, 9.333333, 20.333333, 18.666667)
after the rows. The target applies the rule for rows arriving in an empty list, whenever the button appeared. One earlier probe that recorded
this setup whole, with shorter waits before each reading, did not agree across three oracle runs and was discarded (ADR-0075); what varied
in it is not known.

### Upper material image of a short list

A toolbar item with content shows the upper image, frame (-120, -166, 642, 332) and alpha 0.01, on a large-title list too short to scroll:
`arriving_search_list_toolbar_item`, `arriving_search_list_all_features` (also while its list is empty) and the mounted-first
`first_screen_links_*` with a toolbar button. Without one the image is hidden with a zero frame, also after the list replaced other content
(`arriving_search_large_list`, `list_late_rows`). The target follows this on a stack's first screen, which also gives the launch recording's
image.

## The launch of a list that is loaded, written and then queried

[Tests/LaunchOrderApp](../../../Tests/LaunchOrderApp/src/Sources/LaunchOrder/LaunchOrderApp.swift) is an app of the project's own with this order of
work. A scene delegate asks `notificationSettings()` when the scene becomes active and publishes the answer through a current-value subject; a
toolbar button shows unless the status is authorized. A `@Query` in a view behind the whole content of the navigation stack, there from the first body
on, hands its rows to the screen's state in `onChange` without `initial`. A progress view stands while a `URLSession` request, answered by the app's own
`URLProtocol` (under the oracle's scenario runner, by a fixture of the same bytes), and a write by a `@ModelActor` run; then a flag shows the searchable
list. Each line is the time in milliseconds since the app's initializer and a step; the image size is that of the search field's image,
sampled each 1/60 second when it changes and 100 ms after each step. The request file
[SwiftUI_LaunchOrderRecording.json](../../../Tests/app-recordings/SwiftUI_LaunchOrderRecording.json) asks for both recordings of the app.

A second view behind the content logs `EnvironmentValues.accessibilityEnabled`, at first and at each change. The request file
[SwiftUI_MagnifierUnderClient.json](../../../Tests/app-recordings/SwiftUI_MagnifierUnderClient.json) asks for both recordings of the app with that
line: [recorded-launch.json](../../../Tests/LaunchOrderApp/recorded-launch.json), the oracle's standalone launch (`app-launch`), and
[recorded-trees.json](../../../Tests/LaunchOrderApp/recorded-trees.json), the same app launched by the UI test runner (`app-scenario`, "scenario"
below). "Target" is `tools/app-scenario --source-directory Tests/LaunchOrderApp --steps 0`. Times are milliseconds since the app's initializer.

| Step | Oracle, standalone | Oracle, scenario | Target, scenario |
|---|---|---|---|
| `accessibilityEnabled` first read false | 100.4 | 565.3 | 96.7 |
| the scene became active | 215.9 | 685.1 | 164.4 |
| settings requested | 218.5 | 687.4 | 192.0 |
| settings arrived, status 0 (not determined) | 231.0 | 701.5 | 225.2 |
| the button appeared | 241.8 | 772.2 | 234.7 |
| the rows changed to 6 | 147.5 | 699.1 | 241.1 |
| the write ended | 136.3 | 701.6 | 263.5 |
| first body with the list | 137.4, 0 rows | 704.7, 6 rows | 265.7, 6 rows |
| image first read in the field, larger | 218.4 | 868.6 | 295.9 |
| `accessibilityEnabled` changed to true | never | 1804.9 | 1443.7 |
| image read smaller | 230.4 | 1810.4 | 1457.7 |

**Under the test runner the arrival of the accessibility client makes the image smaller.** The field is presented with its rows and the button,
with the larger image. About a second later, with no step of the app in between, `accessibilityEnabled` changes to true, and 5 ms after that the
image is read smaller. The client's arrival is a change of the environment under a presented field ("A change under a presented field"). In the
standalone launch the value stays false, and there the image shrinks while the field's rows and button arrive.

**When the client arrives.** The client does not wait for the app's work or for its animations.
[Tests/ClientArrivesApp](../../../Tests/ClientArrivesApp/src/Sources/ClientArrives/ClientArrivesApp.swift) is an app of the project's own that
shows a progress view alone while its own task sleeps for three seconds, then a searchable list of three rows with a toolbar button. Its request
file [SwiftUI_ClientArrivesAtRest.json](../../../Tests/app-recordings/SwiftUI_ClientArrivesAtRest.json) asks for the launch under the UI test
runner, [recorded-trees.json](../../../Tests/ClientArrivesApp/recorded-trees.json):

| Step | Milliseconds since the app's initializer |
|---|---|
| `accessibilityEnabled` first read false, the progress view appeared | 564.0, 564.2 |
| no search field | 686.3 |
| `accessibilityEnabled` changed to true | 1739.5 |
| the load ended | 3730.2 |
| `accessibilityEnabled` read true again, the list appeared | 3788.4, 3788.5 |
| image first read in the field, 20.666667 x 19.333333 | 3937.8 |

The value changed while the progress view ran and the task was asleep, about 2 seconds before the load ended. **The field that is presented after
the client arrived keeps the larger image**: the log has no later size, and the recorded tree of the step has 20.666667 by 19.333333. The same recording has
`waitHeldAtFirstReading` false: the list was not there at the runner's first reading. Replayed on the target (a scratch copy with a
package manifest added), the step's tree matches; the log differs in its times and has no second reading of false.

So in the two recordings under the runner, how long an app loads decides what its searchable screen ends as: the client arrived after the field
of the launch-order app, whose list came about 0.2 seconds after its first screen, and before the field of this app. The value changed 1176 ms
after it was first read here and 1240 ms in the launch-order scenario; no step of either app precedes the change. The two recordings do not
determine what sets that time.

The target takes for the client a read of the session's screen (`nashi tree`, or the read of an input command) that finds the screen as the read
before it left it. That read is answered with the screen without the client, and the app reacts after the answer. No time is fitted: an app
nothing reads has no client. So a plain reading of a loading screen twice brings the client during the load, and of a short load it can bring
the client where the recordings have it arriving under the field ("Not probed").

The scenario replay does not use that rule. It reads without counting and brings the client in the order the recording of the same scenario
shows ([oracle/README.md](../../../oracle/README.md), "Linux replay"): with the first reading that holds the launch step's wait condition if the
condition held at the runner's first reading, else with its own first reading. That the client's arrival and the runner's first reading stand on
the same side of the app's own work is taken from these two apps; an app whose client arrives between its first reading and its field would be
replayed with the field before the client.

**Order of the rows and the write.** In the scenario log, and in the standalone log recorded before the value was logged, what a `@ModelActor` saves
reached the `@Query`'s `onChange` before the awaited call returned, and the list's first body had 6 rows; the target follows this, as
`SwiftData/Query/delivery_after_actor_*` record it. The standalone log above has the other order: "write ended" and a first body with 0 rows come
before "rows changed to 6". So the order is not fixed in an app's launch.

A SwiftUI app's root view has appeared and subscribed before the scene becomes active: it receives `UIScene.didActivateNotification`. The target
follows this.

Both oracle logs read the value false a second time when the list replaces the progress view (147.4 and 733.9 ms), as a view behind the content that
is new would. The target keeps that view and logs it once.

## A change under a presented field

Four public probes in `SwiftUI/SystemFont` mount the setup of "A button seen before the list arrives" (large title, the button on screen
before a searchable list of two rows replaces a progress view), read the search field's image after the screen has settled, make one change,
and read it again after settling and once more after a further 0.2 seconds. `arriving_search_seen_button_then_unread_environment` changes a
custom environment value written above the screen that no view in it reads, `..._then_toolbar_environment` one that the button's label reads,
`..._then_toolbar_state` a state of the screen that the toolbar builder reads, and `..._then_content_state` a state that only the list's rows
read. In all four goldens the image is (13, 9, 20.666667, 19.333333) before the change and (13, 9.333333, 20.333333, 18.666667) after it, at both
later readings. So one change under a presented field with a button shrinks the image, whether or not any view reads what changed.

The target follows this on a large-title root: after a change of state, of an observed value or of the environment, with a toolbar button on the
screen both when the field was last presented and now. Its own reevaluations (measurement, scrolling, the keyboard) are no such change.

The arrival of an accessibility client changes `accessibilityEnabled` above every screen, which this rule covers; the test runner's client arrives
under the presented field of the launch-order app.

## The field's fill and magnifier

`SwiftUI/SystemFont/resting_glyph_and_capsule_points` draws an empty light field with the prompt `Find`: two points of its capsule are
(252, 252, 255) over the grouped background (242, 242, 247), and the darkest point in the magnifier's box is (0, 0, 0).

The target fills the capsule, round at both ends, with the color of the shape behind a bar's button, (251, 251, 255)
([NavigationStack](NavigationStack.md#the-shape-behind-a-text-button-in-the-bar)), one step from the field's recorded value. The recorded
trees give the views of the field no background color and no corner radius, so the fill is a layer. The capsule and the close button of
a presented search have the bar's [shadow and rim](NavigationStack.md#the-shadow-and-the-rim). The dependence on the backdrop belongs to
the material and is not drawn (PROMPT.md §8, L5).

The recorded trees give the magnifier's `UIImageView` the tint (0, 0, 0, 1) in the light style
(`SwiftUI/SystemFont/resting_searchable_titled`). The target paints in that view's tint the icon that the table of
`Sources/UIKit/SystemIcons` gives `magnifyingglass`, from Material Symbols (PROMPT.md §2.2 item 10), in its light weight and as large as
the larger recorded box of the image view allows. The clear mark beside a query is its `xmark.circle.fill`, gray, as large as the image
view allows, and the mark of the close button of a presented search ([Searchable](Searchable.md)) is its `xmark`, black, 14 points
square. Their drawings, and the gray of the clear mark, are compared with no observation.

## The placeholder's drawing

An empty field draws its prompt. `SwiftUI/SystemFont/resting_prompt_ink` records the darkest point in the placeholder label's box in the
light style as (113, 113, 115). The target draws the prompt in that color, opaque. It is darker than what `UIColor.placeholderText`
(https://developer.apple.com/documentation/uikit/uicolor/placeholdertext) gives over the capsule. In the dark style, which is not observed,
the target draws the prompt in `UIColor.secondaryLabel`.

An earlier probe, `search_prompt_drawing`, asked for the field's layout and the prompt's pixels together and was discarded after three oracle
runs did not agree (ADR-0075). `SwiftUI/SystemFont/search_prompt_field_layout` records one field at (33, 803), 336 by 38, with one label,
`Search products`, whose `textColor` resolves to (60, 60, 67) at alpha 0.6.

The label's box is not settled. `search_prompt_field_layout` records it at (74.333333, 812), 125.666667 by 20.333333, and the second golden
of `SwiftUI/SystemFont/search_prompt_inked_box` records the same box after a drawing, with the drawn pixels from (75.333333, 815.666667) to
(199.333333, 831.333333). The first golden of that probe had pixels out to x 203, which that box does not reach, so the box differed
between oracle requests ([known gaps](../../known-gaps/SwiftUI/SystemFont.md#the-toolbar-buttons-drawing)).

The target's label reports `UIColor.secondaryLabel`, which resolves to the recorded
color, as its `textColor` and draws the pixels in (113, 113, 115). While it shows a query it reports `UIColor.label`, which is not observed.

`UILabel.textColor` starts as `UIColor.label`, and setting `nil` restores that
(https://developer.apple.com/documentation/uikit/uilabel/textcolor). `UIView.traitCollection` carries the view's effective interface style
(https://developer.apple.com/documentation/uikit/uitraitenvironment/traitcollection).

A field holding a query draws it in `UIColor.label` in place of the prompt. Neither the color nor the position of a drawn query is
observed.

## Not probed

- The fill, the magnifier's tint and the placeholder's color in the dark style: `SwiftUI/SystemFont/dark_search_field_points` asked for
  them; the oracle's runs did not agree and it is discarded.
- The drawn baseline of the placeholder.
- What sets the time at which the test runner's client arrives. Recordings of apps whose list comes at several times between 0.2 and 3 seconds
  after the first screen would bound it for one oracle run.
- Whether a modifier's view behind `if`/`else` content is new when the branch changes, as the second false reading suggests.
- A change under a presented field on a screen with no toolbar button, on an inline-title or pushed screen, or on the first screen after a return
  from a pushed one. The same four probes without the button would settle the first. The target keeps the larger image in all of these.
- Text typed, set through the binding after mount, or the field focused: `SwiftUI/Searchable` and the gaps file.
- A pull of the list: no public call delivers a touch in the oracle's host app ([TouchEvents](../UIKit/TouchEvents.md)).
- Other screen sizes, landscape, and the iPad layouts that [guide] describes.
- A field on a screen without a large title, or on a pushed screen, that sees a list replace its content, its first rows or its first button.
- A presented list that already has rows and gains more, or loses all and gains them again, and one whose first rows arrive while its screen
  is covered.
- A presented field whose toolbar button disappears and appears again, one on a screen that gains several toolbar items at once, and one under
  which a push puts a screen with a toolbar item.
- A field that the screen covers and shows again after its content changed.

  In all these cases the target keeps the larger image.
- A toolbar item on a short list of an inline-title screen, of a pushed screen, or of the first screen after a return from a pushed one. The
  target keeps the upper image hidden, except on a searchable list that replaced the screen's content.
- The navigation list's top and bottom material region dimensions and opacity as the list becomes scrolled or the hosting window is resized. The at-rest snapshots establish the pinned screen's regions only. In particular the indicator length for arbitrary row heights remain unprobed.

## Probe coverage

The four `arriving_search_seen_button_then_*` probes of "A change under a presented field" were added for the MagnifierUnderClient item,
within the count its goal gives. Their holdout sample covers only a change of an environment value that the button's label reads.

The public `SwiftUI/SystemFont/arriving_search_*` and `SwiftData/Query/delivery_after_actor_*` probes, with their holdout samples and goldens, were
added in answer to findings of the LaunchBarGeometry item and are a closed set for it. The four `arriving_search_*_button` probes of
"A button seen before the list arrives" were added for the MagnifierButtonOrder item, within the count its goal gives, and the five
`arriving_search_seen_button_*` probes there replace one quarantined probe of that setup. The rules above for a field that arrives late and for the
upper material image rest on the `arriving_search_*` goldens. Those of these public probes that do not build on the target are named in
[the SystemFont gaps](../../known-gaps/SwiftUI/SystemFont.md) and [the Query gaps](../../known-gaps/SwiftData/Query.md).

The mounted public cases record the titled list without modifiers and with each modifier, the search modifier on the stack, untitled and fixed-color roots, explicit automatic placement, a custom prompt, and a list outside a navigation container. Empty builder, explicit empty view and counted empty content distinguish the toolbar cases. The complete chain and its reordered form cover the first screen. Separate UIKit walks observe search and refresh controls by their public types. Each mount records binding writes, refresh calls, counts, geometry preferences, public navigation bar frames and the structural snapshot at rest. The oracle results are summarized above. The UIKit declarations have compile probes in `UIKit/UIRefreshControl`, `UIKit/UISearchBar`, `UIKit/UISearchTextField` and `UIKit/UITextField`; the existing `UIKit/UIScrollView` compile probe covers `refreshControl`. The new compile probes reference typed getters, setters, methods and initializers without executing them.

### System-font and strict geometry coverage after the width finding

The strict mounted cases retain their preference frames, insets, counters and public UIKit inspection. They also record the global frames of every search text field and refresh control. Their root environment specifies BIZUDGothic-Regular, as does the explicit prompt they supply. The existing string navigation title is rendered in the system's own title style. The full mounted snapshots, including that title, the search field's own labels and the image views, are now also recorded by corresponding public cases under `SwiftUI/SystemFont`, where the system-font comparison rules apply. The complete original observations are preserved there. The list outside a navigation stack has no search field or title and retains its strict snapshot. The holdout coverage samples these same behaviors in both areas, with the files under `conformance/holdout/`. New oracle recordings and target verification are pending.

### Navigation link list composition

The first-app launch recording in `docs/first-app-trees.md` includes the list,
refresh region, navigation bar and bottom search field in one tree. The
`first_screen_chain` and `first_screen_reordered` probes above use ordinary
color rows and an empty toolbar item. They leave open whether navigable rows,
a visible toolbar item, or the order of the modifiers affects where those
regions are inserted in the tree.

The public `SwiftUI/SystemFont/first_screen_links_full_chain` probe mounts a
fresh window with a titled stack and two value links to a registered destination.
It records the resting window snapshot, including child order and frames, with
an empty search binding, an idle refresh handler, and a 24-point color button
in the automatic toolbar item. The matching `first_screen_links_without_search`,
`first_screen_links_without_refresh`, and `first_screen_links_without_toolbar`
probes each remove one modifier while preserving the other two. Compare their
snapshots to locate the subtree and sibling order contributed by that modifier.
`first_screen_links_refresh_first` swaps search and refresh, and
`first_screen_links_toolbar_before_refresh` swaps refresh and toolbar. The
frames and child sequences distinguish modifier nesting order from a fixed
container ordering. `first_screen_links_empty_toolbar` replaces the visible
item with an empty item to distinguish the presence of the toolbar modifier
from the presence of its rendered content. The cases use the same window,
rows, title and destination registration. Navigation chrome uses the system
font, so the snapshots belong to `SwiftUI/SystemFont`.
The first oracle run recorded all seven cases. In the earlier `first_screen_links_combined`,
the two row backgrounds at y=168 and 258 precede the 34-point title at y=119.666667.
The top and bottom material nodes, indicator, refresh region, inline title and
search icon follow in that order. `first_screen_links_refresh_first` and
`first_screen_links_toolbar_before_refresh` retain the same public class sequence.
`first_screen_links_without_refresh` removes the refresh region and its two
public descendants. `first_screen_links_without_search` removes the bottom
material's three public nodes and the search icon. Both
`first_screen_links_without_toolbar` and `first_screen_links_empty_toolbar`
retain the combined case's public class sequence. These observations settle
the ordering for the sampled modifier permutations and item contents.

The target run of `make conform FILTER=SwiftUI/SystemFont` reported 17/58 PASS.
All seven added probes fail to compile because their setup uses `Color.blue`
and, for the visible toolbar cases, `Color.green`. Those members are not in
the target's current Color inventory. The hierarchy can instead be measured
with colors constructed through the available initializer. The repaired sources
use explicit UIColor components. The oracle recorded the six comparison cases
again, but the full chain was quarantined because its three runs disagreed.
The quarantine tool discarded that source. The replacement
`first_screen_links_full_chain` asks the same question with a 0.25-second
settling interval instead of 0.12 seconds. The replacement now has a golden,
and all seven repaired or replacement cases compile on the target. Their
first reported differences are the navigation title widths.

### First-screen replay changes

The launch recording in `docs/first-app-trees.md` places the navigation bar
at y=62 even though the app applies `ignoresSafeArea()` outside the navigation
stack. Its expanded title is inside the list subtree, after the two row
backgrounds and before the material nodes. On the target the expanded proposal
had moved the bar to y=0 and the conditional list had lost its scrolling-list
layout marker. The navigation container now distinguishes its full frame from
the safe content region, and an implicit container with a single scrolling
list retains that marker. The window's effective public child sequence now
matches in the scenario.
The `SearchableField` public judge reports 23/23 PASS. `NavigationStack` retains
33/81 PASS, `FormControls` retains 59/65 PASS, and `ViewCore` retains 234/235
PASS. The `SystemFont` rerun after these layout changes still reports 17/58
PASS with the same 41 failing public probes.

The app also mounts a group of controls in a VStack inside a bottom-trailing
overlay. The app oracle records distinct control origins. Explicit horizontal
and vertical stacks now establish their own layout mode when built within an
overlay. The target control origins are distinct, but their y positions and
the segmented control and slider widths still differ from the recorded tree.

The scenario now reaches the navigation title's accessibility frame comparison.
Its large title is 155.333333 points wide in the oracle and 159 points wide
on the target. The existing system-font observations do not establish how to
derive arbitrary title widths for the simulator's font from the target face.
After distributing Group frame and padding modifiers and distinguishing an
initially-on switch, `make build` again exited 0 with zero errors and warnings.
The requested clone-and-replay command exited 1 at the same title accessibility
frame width comparison. The expanded SystemFont probe set has 90 cases;
the judge after the Group change reported 18/90 PASS, 72 FAIL. The adjacent
ViewCore, FormControls and List judges retained 234/235, 59/65 and 58/62 PASS.

The outer safe-area observations are now in NavigationStack's first-screen
section, and the padded control overlay observations are in FormControls.
The material cases below still leave the effect of list update history open.

### Upper material visibility with varying list content

The oracle observations above leave open whether the upper material image
changes because content overflows the viewport, because the list uses links,
or because of row heights or counts independently. Ten public
`SwiftUI/SystemFont/list_upper_material_*` probes retain the titled searchable,
refreshable stack. They vary two 60-point rows versus two 350-point rows,
eight rows of 40, 60 or 80 points, and sixteen 40-point rows. Matched short,
medium and overflowing cases use ordinary rows instead of value links.
They record every public `UIImageView` in traversal order (frame in the
window, hidden state, view alpha and layer opacity), the scroll frame, content
size and offset, content and adjusted insets, and the hierarchy to locate the
upper and lower material regions among those images. None reads image pixels
or private class names. The actual scroll geometry permits comparison against
the viewport even when the list's spacing or link labels change effective
row heights. All ten new recordings report a hidden, zero-frame upper image
with alpha and layer opacity zero, including `list_upper_material_many_short_links`
and `list_upper_material_many_short_plain` (content height 1050 in an
874-point viewport with adjusted insets 168 and 86). This contradicts the
implementation's overflow criterion. All ten use a ForEach in the list;
the replacement `first_screen_links_full_chain` has two explicit rows and
records the visible upper image at [-120, -166, 642, 332]. The results do
not distinguish row construction, list update history, or a later resting
state as the cause. In particular the first app has a data-backed list
inserted after loading, and its upper image is visible. The visibility
condition still needs recordings that isolate static rows, a ForEach, and a
list inserted or updated after mounting with otherwise identical contents.

Later recordings answer the condition for short lists: the image follows a toolbar item with content
([above](#upper-material-image-of-a-short-list)), which `first_screen_links_full_chain` has and these ten lack.
