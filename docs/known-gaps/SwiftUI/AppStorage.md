<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/AppStorage

The behavior this area covers is in [the memo](../../spec/SwiftUI/AppStorage.md). The following members beside it are not covered and have no
declaration on the target:

- The `AppStorage` initializers for `PersistentIdentifier` and `PersistentIdentifier?`.
- The `AppStorage` initializers for `TabViewCustomization`, `TableColumnCustomization` and `ToolbarLabelStyle`.
- `SceneStorage`.

## Not verified against the oracle

- The cases under "Not probed" of the memo: `Scene.defaultAppStorage(_:)`, changes by another process and the diagnostic for another raw value type.
- Open, not verified against the oracle: `register(defaults:)` through `standard` or an object of another suite, for a key with no dot read by a
  property of a named suite. Neither the evaluations at the registration nor the value shown at a later evaluation for a `@State` change is
  recorded. The target does not hear the registration. The nearest recordings are a registration through another object of the same suite, which
  is heard (`unheard_registration_of_a_plain_key`), and one through `standard` for a dotted key, which is not (`outside_changes`). A recording
  that registers through each of the two objects and then changes a `@State` would settle it; the probe set is closed.

## Probes left failing

`animated_size_written_through_the_property` and `animated_size_written_through_the_store` record the `body` of a custom `Animatable` view during
an animation: the oracle records 40.0, 50.0 and 80.0, the target 2 values. The same change of a `@State` in the same probes does so too: the
target declares no `Animatable.animatableData` (area `SwiftUI/Animatable`) and interpolates no custom `Animatable` view
([Animations](Animations.md)). That a write inside `withAnimation` carries its transaction is shown by `writes_inside_an_animation`.

- Review finding open, not verified against the oracle: `Sources/SwiftUI/AppStorage.swift`:266: What an `AppStorage` property that is not mounted gives after `UserDefaults.set` or `removeObject` changes its key following a write through that same property; the target gives the value last written through the property.
