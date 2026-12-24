<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/EnvironmentActions

The behavior this area covers is in [the memo](../../spec/SwiftUI/EnvironmentActions.md). A name marked "declared" has a declaration that traps when used;
every other name has no declaration on the target. Pages are under https://developer.apple.com/documentation/swiftui.

## Scene phase

- The aggregate phase read in an `App`, and `Scene.onChange(of:)` with which the page's example watches it ([AppScene](AppScene.md)).
- Several scenes with different phases.

- Opening the app's page in Settings from an app with scenes leaves a target app `inactive`: it reaches `background` when its host sends it
  ([UIApplication](../../spec/UIKit/UIApplication.md)), where the recorded SwiftUI app reached it by itself.

## Dismissing

- `EnvironmentValues.isPresented`, the deprecated `presentationMode`, `dismissWindow`, `DismissWindowAction`.
- `dismiss` for a popover, a split view's column or a window.
- `fullScreenCover(item:onDismiss:content:)`, and the frames, appearance calls and drag behavior of a cover beyond what `dismiss` needs
  (the item `SwiftUI/Covers`). `fullScreenCover(isPresented:onDismiss:content:)` is declared.

## Opening URLs

- `OpenURLAction.callAsFunction(_:prefersInApp:)` and `OpenURLAction.Result.systemAction(_:prefersInApp:)` (both iOS 26.0).
- `Link`, links in the markdown of `Text` or in attributed strings, `onOpenURL(perform:)`.
- What happens in the other app: the target has no system apps. Its `UIApplication.open` ends in `nashiUnimplemented` for the schemes of system apps
  (`http`, `https`, `mailto`, `tel` and others, [UIApplication](../../spec/UIKit/UIApplication.md#schemes-of-system-apps)), so the system action for them does too.

## Color scheme and accessibility

- `PreferredColorSchemeKey`. Popovers as the enclosing presentation.
- Reduce Motion switched on: no way to set it on the oracle from a probe, and the target has no setting for it.
- The other accessibility values of the environment (`accessibilityReduceTransparency`, `accessibilityDifferentiateWithoutColor`, and the rest).

## Probes that wait for declarations of other areas

The names below are not declared on the target, so these public probes do not build there.

- `motion_matches_accessibility`: the type `UIAccessibility`.
- `dismiss_pushed_destination_link`: `accessibilityActivate()` and the accessibility members of `NSObject`, the only public way a probe has to
  follow a destination link.

## Probes that fail on `body` counts

The counts of `body` evaluations of `dismiss` readers differ in these: the goldens record them, the target does not reproduce them (memo, Q11):
`dismiss_reader_body_counts`, `dismiss_pushed_value_link`, `dismiss_stack_pushed_in_sheet`, `dismiss_stack_root_in_sheet`,
`dismiss_controller_presented_by_uikit`.

## Colors

`Color.blue` and `Color.green` are semantic colors like `Color.red`: a view can be built with them, and resolving their pixels, comparing them or
using them as a foreground style traps.
