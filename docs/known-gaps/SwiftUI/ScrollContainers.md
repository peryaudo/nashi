<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ScrollContainers

The behavior this area covers is in [the memo](../../spec/SwiftUI/ScrollContainers.md). `S` stands for
`https://developer.apple.com/documentation/swiftui`. Every declaration of this area traps until it is implemented.

## Not declared here

- `ScrollPosition`, `scrollPosition`, `defaultScrollAnchor`, `onScrollGeometryChange`, `onScrollPhaseChange`,
  `scrollTargetBehavior`, `scrollTargetLayout`, `scrollDismissesKeyboard`: `SwiftUI/ScrollPosition`.
- `LazyVGrid`, `LazyHGrid`: `SwiftUI/LazyGrids`. `safeAreaInset`, `safeAreaPadding`: `SwiftUI/SafeAreaInsets`.
- `scrollContentBackground`, `contentMargins`: `SwiftUI/ListStyling`.
- `scrollDisabled` and `EnvironmentValues.isScrollEnabled`, `scrollClipDisabled`, `scrollBounceBehavior`,
  `scrollIndicatorsFlash`, `EnvironmentValues.horizontalScrollIndicatorVisibility` and
  `verticalScrollIndicatorVisibility`, `scrollTransition`, `onScrollVisibilityChange`, `onScrollTargetVisibilityChange`,
  `scrollEdgeEffectStyle`, `scrollEdgeEffectHidden`, `safeAreaBar`, `scrollInputBehavior` (S/scroll-views).
- `Section.init(footer:content:)` and `init(header:footer:content:)`, deprecated, and the collapsible initializers with
  `isExpanded` (S/section).

## Not probed, or not reachable by a probe

- A drag, its distance, deceleration and rubber band (no probe touches); the model is Nashi's.
- Use of a `ScrollViewProxy` while the reader's builder runs, which the page calls a runtime error (S/scrollviewreader).
