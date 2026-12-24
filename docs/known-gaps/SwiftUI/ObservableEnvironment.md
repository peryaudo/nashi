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

- The cases under "Not probed" of the memo: `Scene.environment(_:)` and a full-screen cover.

## Memory

- A closure keeps an observation for every object property it has read since the last change, so one that is given a new instance on each
  evaluation and never sees a write grows by one small record each time.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ShapeViews.swift`:34: Whether a write of an observable object's property that is read only in a custom Shape's path(in:) redraws the shape; the target does not track that read.
