<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ViewCore

The behavior this area covers is in [the memo](../../spec/SwiftUI/ViewCore.md). The following is not covered. Unless marked
"declared", the name has no declaration on the target.

## Left out by the item's goal

- Animations: `View.animation(_:)` and `withAnimation(_:_:)` (declared, trapping), `Binding.animation(_:)`, `ViewModifier.animation(_:)`.
- Transactions: `Transaction`, `Binding.transaction`, `Binding.transaction(_:)`, `ViewModifier.transaction(_:)`.
- `Observable` models: `Environment.init(_:)` for an observable type, `View.environment(_:)` for an object, and dependencies on observable
  properties. Also `StateObject`, `ObservedObject` and `EnvironmentObject`.
- Preferences beyond `preference(key:value:)` and `onPreferenceChange(_:perform:)`: `transformPreference`, anchor preferences, and
  `overlayPreferenceValue` and `backgroundPreferenceValue`.

- `UIHostingController.init(coder:rootView:)` is declared and awaits UIKit's coder initialization, which currently traps.
- Color value semantics and resolution await SwiftUI/Color, including `Color.description`, equality of `Color.red`
  with `Color(UIColor.red)` and `Color(UIColor.systemRed)`, and resolved components in light and dark appearance. Semantic red remains a flexible leaf for structural layout; equality/hash involving semantic red and actual resolution of its color layer trap until that area supplies the behavior.

- Mounted trait propagation awaits UIKit's trait declarations and behavior. The target starts with light scheme, left-to-right direction, and large content size category; `environment_default_locale_and_traits` uses UIKit's undeclared UIUserInterfaceStyle and UISemanticContentAttribute for its setup.
- Preference feedback is bounded by a target work budget of 1024 passes per synchronous render. The oracle has demonstrated 301 synchronous passes; its actual limit remains unknown.
- `EnvironmentValues.description` is the target's own description text, rather than the simulator's text. The public description probe records nonemptiness only.

## Members of this area's types without an entry

- `ForEach`: the initializers from a `Binding` to a collection, with edit actions, from sections and from subviews, and those for tables, tabs, maps, charts
  and attachments. `DynamicViewContent`.
- `Group`: the initializers from sections and subviews. Its conformances to `Scene` and `ToolbarContent` have entries and are not declared.
- `ModifiedContent`: conformances other than `View`, among them `ViewModifier`, so combining two modifiers with `ViewModifier.concat(_:)` is
  missing. Its accessibility methods.
- `EmptyModifier`.
- `GeometryProxy`: everything except `size` and `frame(in:)`, among them `safeAreaInsets` and anchors.
- `CoordinateSpaceProtocol`: `named(_:)`, `scrollView`, `scrollView(axis:)`, `immersiveSpace`; `NamedCoordinateSpace` and
  `View.coordinateSpace(_:)`. The case `CoordinateSpace.named(_:)` is declared, and nothing can give a view a name.
- `EnvironmentValues`: all properties except the five with an entry.
- `Entry` on `Transaction`, `ContainerValues` and `FocusedValues`.
- `UIHostingController`: `sizingOptions` with `UIHostingControllerSizingOptions`, `safeAreaRegions`, and its overrides for modality, the status bar, the home
  indicator, the interface style, key commands, undo, actions, child controllers, transitions of size and container backgrounds. Where
  `UIViewController` declares the member, the inherited one is used.

## Differences from the pinned compiler

- `body` is a public member of `AnyView`, `Color`, `ForEach`, `GeometryReader`, `Group`, `Optional` and `TupleView` on the target, because Swift requires
  a public witness. The pinned compiler offers no such member
  ([WitnessInventory](WitnessInventory.md)). Source that reads it compiles only on the target.
- `ViewBuilder.buildEither` returns `AnyView`
  ([FirstAppInventory](FirstAppInventory.md), "Undocumented signature types").

## Compile probes of the earlier inventories

[FirstAppInventory](FirstAppInventory.md) and [WitnessInventory](WitnessInventory.md) list probes that failed for lack of the `View`
conformances declared here. Those lists predate this area and have not been judged again.

## Public conformance

The target judge reported 196/197 PASS for SwiftUI/ViewCore after the review fixes. The remaining public probe, `environment_default_locale_and_traits`, fails to compile pending UIKit UIUserInterfaceStyle and UISemanticContentAttribute and their corresponding view properties.
