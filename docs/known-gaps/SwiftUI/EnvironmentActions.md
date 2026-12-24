<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/EnvironmentActions

The behavior this area covers is in [the memo](../../spec/SwiftUI/EnvironmentActions.md). A name marked "declared" has a declaration that traps when used;
every other name has no declaration on the target. Pages are under https://developer.apple.com/documentation/swiftui.

## Scene phase

- The aggregate phase read in an `App`, and `Scene.onChange(of:)` with which the page's example watches it ([AppScene](AppScene.md)).
- Several scenes with different phases.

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

- `motion_matches_accessibility`: the type `UIAccessibility` with `isReduceMotionEnabled`
  ([AccessibilityBasics](../UIKit/AccessibilityBasics.md)).
- `dismiss_pushed_destination_link`: `isAccessibilityElement`, `accessibilityTraits` and `accessibilityActivate()` on
  `NSObject`, which the target declares on `UIView` alone; the probe reads them to follow a destination link. Its golden
  records that the oracle's probe could not follow the link either (`activated` false).

## Probes that fail on `body` counts

No rule was found for how often a view that reads `dismiss` is evaluated (memo, Q11), so the target keeps its general behavior, which evaluates such a
reader once unless its presentation changes. These five probes fail by their records of counts alone; every other record equals its golden, which
`test_dismiss_probes_match_all_but_their_counts` in `Tests/NashiBuildTests/test_build.py` holds. A recording that isolates which update evaluates a
reader again could settle them.

| Probe | Records that differ | Largest difference (oracle, target) |
|---|---|---|
| `dismiss_reader_body_counts` | `mounted`, `present`, `close`, `push`, `presentPushed`, `closePushed`, `pop`, and `mounted`, `present`, `close` after `unbound_` and `bare_` | `reader` at `pop`: 11, 1 |
| `dismiss_pushed_value_link` | `pushedCounts`, `settledCounts` | `pushed`: 2, 1 at `pushedCounts`; 1, not counted at `settledCounts` |
| `dismiss_stack_pushed_in_sheet` | the eleven keys ending `Counts` | `reader` and `innerRoot` at `closeCounts`: 12, 1 |
| `dismiss_stack_root_in_sheet` | `afterCounts`, and `presentCounts`, `coverCounts`, `uncoverCounts`, `closeCounts` after `unbound_` and `bare_` | `reader` at `unbound_closeCounts`: 10, 1 |
| `dismiss_controller_presented_by_uikit` | `afterCounts` | `hosted`: 2, 1 |

- Review finding open, not verified against the oracle: `Sources/SwiftUI/EnvironmentActions.swift`:131: Open, not verified against the oracle: a sheet or full-screen cover presented while the presenting hierarchy already has `preferredColorScheme(.dark)` or `(.light)`, that is, the style of the presented controller (traits, background) and the `colorScheme` its content reads.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/EnvironmentActions.swift`:236: A `DismissAction` kept from a pushed screen and called after that screen was popped and another destination was pushed at the same depth.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/EnvironmentActions.swift`:190: A view that reads the scene phase only through `@Environment(\.self)` or through a computed EnvironmentValues property derived from `scenePhase`, when the scene's phase changes.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/EnvironmentActions.swift`:203: `dismiss` called from a UIHostingController embedded as a child of a view controller that UIKit pushed onto a UINavigationController.
