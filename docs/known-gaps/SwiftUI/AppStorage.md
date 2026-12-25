<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/AppStorage

The behavior this area covers is in [the memo](../../spec/SwiftUI/AppStorage.md). The following members beside it are not covered and have no
declaration on the target:

- The `AppStorage` initializers for `PersistentIdentifier` and `PersistentIdentifier?`.
- The `AppStorage` initializers for `TabViewCustomization`, `TableColumnCustomization` and `ToolbarLabelStyle`.
- `SceneStorage`.

## Not verified against the oracle

- The cases under "Not probed" of the memo: `Scene.defaultAppStorage(_:)`, changes by another process and the diagnostic for another raw value type.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/AppStorage.swift`:165: `AppStorage` change detection: after a write that evaluates nothing (through a `UserDefaults` object of the suite never given to a property), the view is evaluated for another reason and then the earlier value is written back through the property or its store; whether the view is evaluated again is not recorded, and the target does not evaluate it.
