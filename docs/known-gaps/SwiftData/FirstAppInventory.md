<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/FirstAppInventory

All 56 public witnesses have oracle goldens. The Query declaration run
reported 53 PASS and 3 FAIL. The type and DynamicProperty conformance
witnesses now pass.

Probe IDs below are relative to this area.

- `compile_Query_init_transaction` and `compile_ownership_member_Query_init`
  wait for the `SwiftUI.Transaction` declaration, which has no inventory
  entry yet. The Query initializer's signature names that type.
- `compile_macro_Query` waits for the Query initializer and the inventory
  entry for `Query.wrappedValue`. The target compiler expands the macro's
  accessor and peer but cannot type-check those references yet.

The witnesses remain public, with their oracle goldens, and are not skipped.

## Undocumented member

- `ModelConfiguration.name` has no documentation page of its own (404 on 2026-12-19). Its `api-docs`
  entry is the witness of the documented requirement `DataStoreConfiguration.name`; its availability on
  `ModelConfiguration` itself is not documented. See `docs/spec/SwiftData/FirstAppInventory.md`.
