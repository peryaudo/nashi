<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ViewCore

The behavior this area covers is in [the memo](../../spec/SwiftUI/ViewCore.md). The following is not covered. Unless marked
"declared", the name has no declaration on the target.

## Left out by the item's goal

- Animations:  `Binding.animation(_:)`, `ViewModifier.animation(_:)`.
- Transactions: `Transaction`, `Binding.transaction`, `Binding.transaction(_:)`, `ViewModifier.transaction(_:)`.
- `Observable` models: `Environment.init(_:)` for an observable type, `View.environment(_:)` for an object, and dependencies on observable
  properties. Also `StateObject`, `ObservedObject` and `EnvironmentObject`.
- Preferences beyond `preference(key:value:)` and `onPreferenceChange(_:perform:)`: `transformPreference`, anchor preferences, and
  `overlayPreferenceValue` and `backgroundPreferenceValue`.

- `UIHostingController.init(coder:rootView:)` is declared and awaits UIKit's coder initialization, which currently traps.
- Color value semantics and resolution await SwiftUI/Color, including `Color.description`, equality of `Color.red`
  with `Color(UIColor.red)` and `Color(UIColor.systemRed)`, and resolved components in light and dark appearance. Semantic red remains a flexible leaf for structural layout; equality/hash involving semantic red and actual resolution of its color layer trap until that area supplies the behavior.

- `EnvironmentValues.description` is the target's own description text, rather than the simulator's text. The public description probe records nonemptiness only.

## Feedback, mounted traits and unchangeable dynamic properties

The rules are in the memo, section "Rules beyond views at rest", and the public probes they cite pass on the target. Not matched:

- After how many passes the oracle ends a feedback loop, if it does. The longest recorded loop has 300 writes. The target cuts
  one render at 1024 passes and schedules the rest, which no recording backs. `preference_feedback_five_thousand` asks this and
  has no golden yet.
- The raw values of `UISemanticContentAttribute`: the type does not conform to `RawRepresentable`. Open, not verified against the
  oracle: no probe records `rawValue` of `unspecified`, `playback`, `spatial`, `forceLeftToRight` and `forceRightToLeft`, or what
  `init(rawValue:)` gives for -1, 0 to 5, `Int.min` and `Int.max`. The conformance waits for those recordings.
- `UIView.semanticContentAttribute = .forceRightToLeft` ends the process on every view but the hosting view, since nothing
  mirrors a view's content.
- By which rule the oracle counts an unchangeable dynamic property as changed once is not known beyond the recorded cases
  (U1 and U2 of the memo).
- Operations that involve semantic red trap; no probe records equality or hashing of colors.

## Open points that need a further probe

The inputs that would settle them are in the memo, section "Not probed".

- Whether the one extra evaluation at the first equal update, recorded for a Bool followed by a String as child input and as State
  (`child_reordered_padded_payloads`, `state_reordered_padded_payloads`), comes from the inner alignment gap alone, and whether an environment value shows it.
- When comparison by declared equality begins for a directly stored State or Environment value that holds a class reference.
- Whether a custom mirror that hides a field affects the comparison of an environment value or a child input.
- Whether a custom `DynamicProperty` that relies on the default `update()` differs from one with an empty `update()`.
- Evaluation counts when a child view, modifier or Equatable State payload contains a weak class reference, with the same live referent,
  a different live referent, and a referent that has become nil. The implementation uses weak-aware runtime reflection to load these fields safely.

## Members of this area's types without an entry

Read against the types' pages on 2026-12-20, 14 types that this area uses are not transcribed whole: `Binding`, `CoordinateSpaceProtocol`, `EmptyView`,
`Environment`, `EnvironmentValues`, `ForEach`, `GeometryProxy`, `GeometryReader`, `Group`, `ModifiedContent`, `UIHostingController`, `View`, `ViewBuilder` and
`ViewModifier`. The largest remainders are `View`, most of whose members belong to other areas, `EnvironmentValues` (159 listed members), `ModifiedContent` (35)
and `UIHostingController` (22). Their entries are filed under `SwiftUI/<Type>`, which is not a target area, with `membersTranscribed` false on the type
([DECISIONS.md](../../../DECISIONS.md), 2026-12-20). What is missing stays so until the type's own area is queued:

- `Environment`: the two initializers from an observable type. `EmptyView`: its conformances to `ChartContent`, `Commands`, `CustomizableToolbarContent`,
  `HomeContent`, `SceneAccessoryContent` and `ToolbarContent`, as far as they exist on the pinned release. `GeometryReader.content`.
  `ViewModifier.concat(_:)`. `ViewBuilder`: the pages of `buildBlock(_:)`, `buildIf(_:)` and `buildLimitedAvailability(_:)` give
  further overloads, for content other than views; only the forms for views have entries.

- `ForEach`: the initializers from a `Binding` to a collection, with edit actions, from sections and from subviews, and those for tables, tabs, maps, charts
  and attachments. `DynamicViewContent`.
- `Group`: the initializers from sections and subviews. Its conformances to `Scene` and `ToolbarContent` have entries and are not declared.
- `ModifiedContent`: conformances other than `View`, among them `ViewModifier`, so combining two modifiers with `ViewModifier.concat(_:)` is
  missing. Its accessibility methods.
- `EmptyModifier`.
- `GeometryProxy`: everything except `size`, `frame(in:)` and `safeAreaInsets` (added for [NavigationStack](NavigationStack.md), see [GeometryProxy](../../spec/SwiftUI/GeometryProxy.md)). Anchors remain undeclared.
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

The 235 public probes of SwiftUI/ViewCore that have a golden pass on the target. `preference_feedback_five_thousand` has no
golden yet and has not been judged.
