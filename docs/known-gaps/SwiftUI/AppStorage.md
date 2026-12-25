<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/AppStorage

The behavior this area covers is in [the memo](../../spec/SwiftUI/AppStorage.md). The following members beside it are not covered and have no
declaration on the target:

- The `AppStorage` initializers for `PersistentIdentifier` and `PersistentIdentifier?`.
- The `AppStorage` initializers for `TabViewCustomization`, `TableColumnCustomization` and `ToolbarLabelStyle`.
- `SceneStorage`.

## Not verified against the oracle

- The cases under "Not probed" of the memo: `Scene.defaultAppStorage(_:)`, changes by another process and the diagnostic for another raw value type.

## Public probes left failing

`written_value_forms`, `write_during_body`, `mismatched_numbers`, `unknown_raw_values` and `registered_fallback_values` stop at
`record("stored", ...)`: it holds the `NSNumber` or `NSString` objects the store answers, and the target's ProbeKit leaves out the set that
records them (`conformance/ProbeKit/README.md`, "Source sets"). The session-picture test
`test_swiftui_app_storage_in_the_picture_of_a_session` covers conversions, an unknown raw value, a registered value, the written forms and a
write during `body`, on values of its own; these probes' records are not compared.
