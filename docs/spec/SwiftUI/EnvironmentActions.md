<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/EnvironmentActions

Spec memo for the environment values `scenePhase`, `dismiss`, `openURL` and `accessibilityReduceMotion`, the types `ScenePhase`, `DismissAction` and
`OpenURLAction` with its `Result`, and the modifier `preferredColorScheme(_:)`, on iPhone. Sheets are in [Sheet](Sheet.md), pushed screens in
[NavigationStack](NavigationStack.md), the scene's life cycle in [SceneLifecycle](../UIKit/SceneLifecycle.md), the dark style in [Appearance](Appearance.md), and
`colorScheme(_:)` in [EnvironmentTraits](EnvironmentTraits.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/EnvironmentActions.md).

## Scope

What must match: the values read from the environment, the `Bool` an open action reports and the calls of its handlers, and, after a `dismiss` or a change of
the preferred scheme, the snapshot, the global frames, the `body` counts and the calls of `onAppear`, `onDisappear` and `onDismiss`. `scenePhase` follows the
life cycle of the scene. `dismiss` works in a sheet, a full-screen cover and a pushed screen. At most 50 public probes; the set is closed.

One exception, for how often a view that reads `dismiss` is evaluated (Q11): no rule was found, so the target keeps its general behavior and holds no count
for a single case (PROMPT.md §7.6, "When no rule explains the recordings"). The five probes named under "Records of counts" may fail by those records alone.

## Records of counts

In the goldens of the five probes a record of counts is one whose value maps reader names to numbers. All their other records must be equal on the target, held
by a unit test there, because a probe that fails guards nothing. The test builds and runs these five probes alone, not the area, and stays well inside its time
limit on a loaded machine. A difference in one of those other records is a defect, not a gap.

The test starts neither `tools/conform` nor any other program that takes a lock of its worktree: `make check` runs the probes beside the unit tests and holds
`runner.lock` meanwhile, so such a call could only wait until its time limit. It builds the sources of the five probes with `ProbeKit` for the target in a
directory of its own, runs them there, and compares their records with the goldens by `tools/comparator/compare.py`, the records of counts left out. It passes
while another process holds `runner.lock`, and fails when a record that is no count is changed.

| Probe | Records of counts | Every other record |
|---|---|---|
| `dismiss_reader_body_counts` | `mounted`, `present`, `close`, `push`, `presentPushed`, `closePushed`, `pop`, and `mounted`, `present`, `close` after `unbound_` and `bare_` | the keys ending `Presented` |
| `dismiss_pushed_value_link` | the keys ending `Counts` | the keys ending `Shown`, `Events`, `Presented`, and `settledTree` |
| `dismiss_stack_pushed_in_sheet` | the keys ending `Counts` | `afterShown`, `afterEvents`, `afterPresented` |
| `dismiss_stack_root_in_sheet` | the keys ending `Counts` | `afterShown`, `afterEvents`, `afterPresented` |
| `dismiss_controller_presented_by_uikit` | `presentedCounts`, `afterCounts` | the keys ending `Shown`, `Events`, `Presented`, and `hasWindow` |

## Sources

Fetched 2026-12-23, one page a second, in the JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
S stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [phase] | S/scenephase, with S/scenephase/active, /inactive and /background |
| [envPhase] | S/environmentvalues/scenephase |
| [dismiss] | S/environmentvalues/dismiss, S/dismissaction, S/dismissaction/callasfunction() |
| [presented] | S/environmentvalues/ispresented |
| [envURL] | S/environmentvalues/openurl |
| [URL] | S/openurlaction, /callasfunction(_:), /callasfunction(_:completion:), /init(handler:) |
| [result] | S/openurlaction/result, /handled, /discarded, /systemaction, /systemaction(_:) |
| [motion] | S/environmentvalues/accessibilityreducemotion |
| [pref] | S/view/preferredcolorscheme(_:), S/preferredcolorschemekey |
| [cover] | S/view/fullscreencover(ispresented:ondismiss:content:) |

The pages describe a later SDK than the pinned oracle (Xcode 26.3, iOS 26.2). The cover's page writes `ContentBuilder`; the declaration keeps `@ViewBuilder`.

## Documented behavior

### Scene phase

- D1. `ScenePhase` has the cases `active`, `inactive` and `background`, and conforms to `Comparable`, `Equatable`, `Hashable` and `Sendable` [phase].
- D2. `active`: the scene is in the foreground and interactive. It need not be frontmost. `inactive`: in the foreground, but it receives no events and should
  pause its work; it may be hidden or in the app switcher, and a scene may only pass through it on the way to `background`. `background`: not visible; the app
  should expect to be terminated, and the scene can also become active again [phase].
- D3. The value depends on where it is read. In a view it is the phase of the scene that contains the view. In an `App` it is an aggregate: `active` when any
  scene is active, `inactive` when none is [phase].
- D4. A view reacts to a change with `onChange(of:)` on the value [phase]. The environment value can be set as well as read [envPhase].

### `dismiss`

- D5. `dismiss` gives a `DismissAction`, which is called as a function. It dismisses a modal presentation, such as a sheet or a popover, and pops the current view
  from a `NavigationStack` [dismiss].
- D6. What it does depends on the environment it was read from. An action read by the presenting view does not dismiss the sheet that view presents, even when
  called from the sheet's content closure [dismiss].
- D7. It does nothing for a view that is not presented [dismiss]. `isPresented` tells whether a view is presented [presented]; it is not part of this item.

### `openURL`

- D8. `openURL` gives an `OpenURLAction`, which is called with a URL, and optionally with a completion that takes a `Bool`. The completion runs once it is known
  whether the URL can be opened, possibly before the opening has finished [envURL, URL].
- D9. The system's default action depends on the URL: a universal link opens in its app when possible, else in the default browser [envURL].
- D10. An app replaces the action for a subtree with `environment(\.openURL, OpenURLAction { url in ... })`. `Link` and links in `Text` then use it too [envURL, URL].
- D11. The handler returns a `Result`. `handled` means it opened the URL, and the completion gets `true`. `discarded` means it threw the URL away, and the
  completion gets `false`. `systemAction` asks the system to open the original URL, and `systemAction(_:)` another URL; the completion's value then depends on
  whether the system could open it [result].

### Reduce Motion

- D12. `accessibilityReduceMotion` is a read-only `Bool`: whether the system's Reduce Motion preference is on. When it is, the interface should avoid large
  animations [motion].

### `preferredColorScheme(_:)`

- D13. It sets the preferred scheme of the nearest enclosing presentation, such as a popover, a sheet or a window, and overrides the user's choice of Dark Mode
  for that presentation [pref].
- D14. The value goes up from the modified view to the presentation and then down to everything in the presentation, not only the modified subtree [pref].
- D15. `nil` states no preference, and the system's scheme applies if nothing else prefers one [pref].
- D16. A modifier further out replaces the preference of one inside it, with `nil` too. Among different non-nil values of sibling branches, the first in view
  order wins [pref]. So in a stack of `Text("First").preferredColorScheme(.light).preferredColorScheme(nil)`, a second view preferring `.dark` and a third
  preferring `.light`, the result is dark.
- D17. The scheme that applies to a view is read from `colorScheme` [pref].

### Full-screen cover

- D18. `fullScreenCover(isPresented:onDismiss:content:)` shows a modal view that covers as much of the screen as possible while the binding is true. `onDismiss` is
  optional and runs at dismissal [cover]. It is declared here because `dismiss` must work in a cover.

## Declarations

In `Sources/SwiftUI/EnvironmentActions.swift`. The entries of the four `EnvironmentValues` members are under `SwiftUI/EnvironmentValues`,
those of the two `View` methods under `SwiftUI/View`, the rest under this area.

## Oracle answers

The names are public probes of this area.

Scene phase:

- Q1. The order is `background` < `inactive` < `active` (`phase_order`).
- Q2. A view in a hosting controller that UIKit code mounted reads `background` in an active scene, and so does one in no window
  (`phase_hosted_window`, `phase_detached_controller`), also in a sheet it presents (`phase_read_in_sheet`).
- Q3. `EnvironmentValues()` gives `background`, `accessibilityReduceMotion` false, a `dismiss` that returns, and an `openURL` that reports false
  for a scheme nobody handles (`phase_default_value`, `motion_default_value`, `dismiss_default_environment`, `url_default_environment`).
- Q4. Posting the four scene notifications from app code changes nothing there (`phase_posted_deactivation`, `phase_posted_background_cycle`).
- Q5. In a launched SwiftUI app (`Tests/ScenePhaseApp`, recorded in `Tests/ScenePhaseApp.recorded-launch.json`) `App.body` first reads
  `background` and reads `inactive` before `UIScene.willEnterForegroundNotification`, `active` before `didActivateNotification`, `inactive` before
  `willDeactivateNotification` and `background` before `didEnterBackgroundNotification`, each ahead of the app's own observers. A view's first
  evaluation reads `inactive`; its later ones and its `onChange(of:)` come after the notification. The change to the background reports
  `inactive` as the old value. After `open` of the Settings URL the app reaches the background 1 s after it resigns, timed to half a second.
- Q6. A written value is read beneath it and stays over the posted notifications (`phase_environment_override`, `phase_override_after_posted_change`).

`dismiss`:

- Q7. In a sheet and in a cover the call writes false to the binding before it returns; at rest the binding was written again, then `onDismiss` ran,
  then the content's `onDisappear` (`dismiss_sheet_order`, `dismiss_cover_order`). A cover's controller has the style `overFullScreen` and fills the
  screen (`cover_closed_by_binding`).
- Q8. A pushed screen leaves after the call returns: the path still holds its element then (`dismiss_pushed_value_link`). At the root of a stack in a
  sheet the sheet is dismissed with one write of false; on a pushed screen of it the stack pops (`dismiss_stack_root_in_sheet`,
  `dismiss_stack_pushed_in_sheet`). A destination link could not be followed by the probe (`dismiss_pushed_destination_link`).
- Q9. At the root of a mounted hosting controller, and at the root of its stack, nothing happens. A hosting controller UIKit presented is dismissed,
  one UIKit pushed is popped (`dismiss_outside_presentation`, `dismiss_controller_presented_by_uikit`, `dismiss_controller_pushed_by_uikit`).
  A mounted view that leaves its window runs `onDisappear` in a later turn.
- Q10. Two calls write false twice and dismiss once. A kept action writes false again, and dismisses a later presentation of the same modifier
  (`dismiss_called_twice`, `dismiss_kept_action_later`). The presenter's action does not dismiss its sheet (`dismiss_action_of_presenter`).
- Q11. A reader of `dismiss` in a stack is evaluated again where a sibling that reads nothing is not. After the steps each probe records:
  at mount 3 times; in a sheet, 2 at the root of a stack with no destination (`dismiss_stack_root_in_sheet`, `bare_`). A sheet presented or
  dismissed over the stack adds 2 in most cases, and 4 for the presentation in the first case of `dismiss_reader_body_counts`, whose destination
  captures a value. Closing the sheet around the stack adds 3 (`unbound_`, `bare_`, `dismiss_stack_pushed_in_sheet`). A push leaves the root
  reader and evaluates the pushed reader twice; a sheet over a pushed screen adds 1 when presented and none when dismissed
  (`dismiss_stack_pushed_in_sheet`). These counts give no rule; see "Not probed".

`openURL`:

- Q12. A handler and, for `handled` and `discarded`, the completion run before the call returns; the system's answer comes later
  (`url_custom_handled`, `url_custom_discarded`, `url_default_action_unknown_scheme`).
- Q13. With a scheme nobody handles the completion gets false.
- Q14. `systemAction` and `systemAction(_:)` go to the system, not to an outer handler (`url_system_action_in_nested_actions`). An action made with
  `init(handler:)` and called without being put into the environment runs its handler, and for `systemAction` the completion is never called
  (`url_action_used_outside_environment`).
- Q15. Without a completion a `discarded` result only runs the handler (`url_discarded_without_completion`).

Reduce Motion:

- Q16. False, equal to `UIAccessibility.isReduceMotionEnabled` (`motion_hosted_value`, `motion_matches_accessibility`). The target reads it
  from the environment, whose default is off (Q3); it has no setting that would supply another value.

Preferred color scheme:

- Q17. The hosting controller's `overrideUserInterfaceStyle` is set; its traits and its view's become dark while the view's own override and the
  window stay unchanged. The modified view, its siblings and its parents read dark (`scheme_window_traits`, `scheme_controller_override`,
  `scheme_root_readers`).
- Q18. The first evaluation reads the old scheme, and a reader of `colorScheme` is evaluated once more (`scheme_change_of_value`).
- Q19. In a sheet only the sheet turns dark; after `nil` or removal of the modifier the earlier style returns (`scheme_preferred_in_sheet`,
  `scheme_return_to_nil`, `scheme_modifier_removed`).
- Q20. The D16 results hold, and an inner `environment(\.colorScheme, .light)` still reads light (`scheme_outer_replaces_inner`,
  `scheme_sibling_preferences`, `scheme_inner_environment_value`).
- Q21. A pushed screen's preference turns the root screen and the bar dark, and the pop restores them (`scheme_preferred_in_pushed_screen`).

## Not probed

- Q5 for the return from the background to the foreground: the recording ends in the background. The target follows the same notifications back.
- The rule by which readers of `dismiss` are evaluated again (Q11). The counts are recorded but not derived from anything the target models, and
  a table of them would fit only the recorded cases, so the target evaluates such a reader only when its presentation changes. Push and pop in a
  stack without a bound path have no probe: a probe cannot follow a link there. The probe set is closed, so this is a named gap.
- `dismiss` in a controller both presented and pushed, and on a screen that is covered in its stack: the target pops first, and pops the screen with
  those above it.
- A presenter's preferred scheme changing while its sheet is up.
- Whether a scene app hears `UIScene.didEnterBackgroundNotification` before or after `UIApplication.didEnterBackgroundNotification`: the target posts
  the scene's first.
