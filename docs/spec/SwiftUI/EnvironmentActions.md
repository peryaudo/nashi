<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/EnvironmentActions

Spec memo for the environment values `scenePhase`, `dismiss`, `openURL` and `accessibilityReduceMotion`, the types `ScenePhase`, `DismissAction` and
`OpenURLAction` with its `Result`, and the modifier `preferredColorScheme(_:)`, on iPhone. Sheets are in [Sheet](Sheet.md), pushed screens in
[NavigationStack](NavigationStack.md), the scene's life cycle in [SceneLifecycle](../UIKit/SceneLifecycle.md), the dark style in [Appearance](Appearance.md), and
`colorScheme(_:)` in [EnvironmentTraits](EnvironmentTraits.md). What is left out is in [the gaps file](../../known-gaps/SwiftUI/EnvironmentActions.md).

## Scope

What must match: the values read from the environment, the `Bool` an open action reports and the calls of its handlers, and, after a `dismiss` or a change of
the preferred scheme, the snapshot, the global frames, the `body` counts and the calls of `onAppear`, `onDisappear` and `onDismiss`. `scenePhase` follows the
life cycle of the scene. `dismiss` works in a sheet, a full-screen cover and a pushed screen. At most 50 public probes.

## Sources

Fetched 2026-12-23, one page a second, in the JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
S stands for `https://developer.apple.com/documentation/swiftui`. No golden of this area exists yet.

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

In `Sources/SwiftUI/EnvironmentActions.swift`, every body trapping. The entries of the four `EnvironmentValues` members are under `SwiftUI/EnvironmentValues`,
those of the two `View` methods under `SwiftUI/View`, the rest under this area. The cases of `ScenePhase` are declared in the order `background`, `inactive`,
`active`; that order is a placeholder, and `<` traps until a golden fixes the order (Q1).

## Unspecified: confirm with a probe

Scene phase:

- Q1. The order of `Comparable`: the result of sorting the three cases.
- Q2. The value a view reads in a hosting controller mounted in a UIKit app's window: `active` as the scene's activation state is `foregroundActive`, or another
  case because SwiftUI did not make the scene. The same in a view of a controller that is in no window.
- Q3. The value in `EnvironmentValues()` of each of the four members (`openURL` by what a call of it does).
- Q4. Which events change the value: whether posting the public notifications `UIScene.willDeactivateNotification`, `didEnterBackgroundNotification`,
  `willEnterForegroundNotification` and `didActivateNotification` for the window's scene from app code changes what a view reads, and what it reads after each.
- Q5. In an app that leaves the active state for real: at which of the callbacks of [SceneLifecycle](../UIKit/SceneLifecycle.md) the value becomes `inactive`,
  `background` and `active` again, and the value at the first evaluation during launch. Needs a recording of a launched app.
- Q6. A value set with `environment(\.scenePhase, ...)`: whether views beneath read it, and whether a later change of the real phase reaches them.

Dismiss:

- Q7. In a sheet and in a cover: whether the binding is false already when the call returns, the order of the write, the content's `onDisappear` and
  `onDismiss`, and the `body` counts of presenter and content.
- Q8. In a pushed screen (pushed by a value link with a bound path, and by a destination link): the path when the call returns, `onDisappear` and the `body`
  counts. In a navigation stack inside a sheet: from the root it dismisses the sheet or does nothing; from a pushed screen it pops or dismisses the sheet.
- Q9. In a view that is not presented (the root of a hosting controller, the root of its navigation stack): that nothing changes, and in particular whether a
  hosting controller presented or pushed by UIKit code is dismissed or popped.
- Q10. A second call right after the first, and a call of a kept action after its presentation has ended: one or two dismissals, one or two `onDismiss`.
- Q11. The `body` count of a view that only reads `dismiss` when something is presented or pushed above it.

Open URL:

- Q12. Whether the handler and the completion run before the call returns or in a later turn, for a custom handler and for the default action.
- Q13. With the default action and a scheme nobody handles: the completion's value.
- Q14. With nested custom actions, what `systemAction` and `systemAction(_:)` from the inner handler reach: the outer handler or the system directly. The same
  for an action built with `OpenURLAction(handler:)` and called without being put into the environment.
- Q15. For a call without completion with a `discarded` result: only that the handler ran, or anything more.

Reduce Motion:

- Q16. The value on the oracle's simulator as configured (expected false), and whether it equals `UIAccessibility.isReduceMotionEnabled`. The setting
  switched on cannot be probed.

Preferred color scheme:

- Q17. At the root of a hosting controller in a window with the light style: what `colorScheme` reads in the modified view, in a sibling outside it and in a parent
  above it, and what shows it in public values: `overrideUserInterfaceStyle` of the window, the controller and its view, and their `traitCollection.userInterfaceStyle`.
- Q18. When it takes effect: the first evaluation reads light or dark, and the `body` counts after mounting and after a change of the value.
- Q19. In a sheet: whether the presenter's views and window stay light; after `nil` or removal of the modifier, whether the earlier style returns.
- Q20. The results of D16 as observed, and the value read beneath an inner `environment(\.colorScheme, .light)` while the presentation prefers dark.
- Q21. In a pushed screen: whether the bar and the root screen take the style, and whether it stays after the pop.
