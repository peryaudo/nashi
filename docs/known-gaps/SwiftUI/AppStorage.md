<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/AppStorage

The behavior this area covers is in [the memo](../../spec/SwiftUI/AppStorage.md). The following members beside it are not covered and have no
declaration on the target:

- The `AppStorage` initializers for `PersistentIdentifier` and `PersistentIdentifier?`.
- The `AppStorage` initializers for `TabViewCustomization`, `TableColumnCustomization` and `ToolbarLabelStyle`.
- `SceneStorage`.

## Not verified against the oracle

- The cases under "Not probed" of the memo: `Scene.defaultAppStorage(_:)`, changes by another process and the diagnostic for another raw value type.
- `register(defaults:)` through an object of another suite or `standard`, for a key with no dot read from a named suite: unrecorded; the target
  does not hear it.

## Probes left failing

`animated_size_written_through_the_property` and `animated_size_written_through_the_store` record the `body` of a custom `Animatable` view during
an animation: the oracle records 40.0, 50.0 and 80.0, the target 2 values. The same change of a `@State` in the same probes does so too: the
target declares no `Animatable.animatableData` (area `SwiftUI/Animatable`) and interpolates no custom `Animatable` view
([Animations](Animations.md)). That a write inside `withAnimation` carries its transaction is shown by `writes_inside_an_animation`.
