<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/ObservableEnvironment

The behavior this area covers is in [the memo](../../spec/SwiftUI/ObservableEnvironment.md). The following members beside it are not covered and have
no declaration on the target:

- `ObservableObject` data flow: `StateObject`, `ObservedObject`, `EnvironmentObject`, `View.environmentObject(_:)` and `Scene.environmentObject(_:)`.
- Focused objects: `FocusedObject`, `View.focusedObject(_:)`, `View.focusedValue(_:)` and `View.focusedSceneValue(_:)` with an object, and
  `@FocusedValue` with an observable type.
- The members of `Observation` itself (`withObservationTracking`, the registrar, the macros) come from the Swift toolchain and are not specified here.

## Probes left failing

- `compile_Bindable` names `TextField`, a type of another area that the target does not declare yet.

## Not verified against the oracle

- The cases under "Not probed" of the memo: `Scene.environment(_:)`, a full-screen cover, a write of the replaced object after one of the
  new, and a view that stops reading its object because its own state changed.
