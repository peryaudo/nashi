<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/FirstAppInventory

All 49 public compile witnesses have successful oracle goldens. After the macro
plugin implementation, the filtered target run reported 44 PASS and 5 FAIL.
The remaining failures relate to the Query declarations deferred to
`SwiftData/QueryDeclarations`.

Probe IDs below are relative to this area.

These witnesses wait for declarations in `SwiftUI/FirstAppDeclarations` and the
associated declarations and macro expansion in `SwiftData/QueryDeclarations`:

- `compile_ownership_type_Query` — `Query` type.
- `compile_Query_init_transaction` — `SwiftUI.Transaction` and `Query`.
- `compile_ownership_member_Query_init` — `SwiftUI.Transaction` and `Query`.
- `compile_conformances_FirstApp` — `SwiftUI.DynamicProperty` and `Query`.
- `compile_macro_Query` — `Query` type and query macro.

The witnesses remain public, with their oracle goldens, and are not skipped.

## Undocumented member

- `ModelConfiguration.name` has no documentation page of its own (404 on 2026-12-19). Its `api-docs`
  entry is the witness of the documented requirement `DataStoreConfiguration.name`; its availability on
  `ModelConfiguration` itself is not documented. See `docs/spec/SwiftData/FirstAppInventory.md`.
