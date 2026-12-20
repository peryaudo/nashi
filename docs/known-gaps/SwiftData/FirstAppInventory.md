<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/FirstAppInventory

All 48 public compile witnesses have successful oracle goldens. The target run reports 26 PASS and 22 FAIL. The declarations exist in
`Sources/SwiftData/SwiftData.swift` except for the Query declarations deferred to `SwiftData/QueryDeclarations`.
The following public witnesses wait for the compiler plugin planned in `SwiftData/Macros`.
The plugin module provides the model or model actor expansion used in each witness.

Probe IDs below are relative to this area.

- `compile_FetchDescriptor_init_arguments`
- `compile_ModelContext_fetch`
- `compile_ModelContext_insert`
- `compile_macro_Attribute_arguments`
- `compile_macro_Relationship_arguments`
- `compile_ownership_macro_Attribute`
- `compile_ownership_macro_Model`
- `compile_ownership_macro_ModelActor`
- `compile_ownership_macro_Relationship`
- `compile_ownership_macro_Transient`
- `compile_ownership_member_FetchDescriptor_init`
- `compile_ownership_member_ModelActor_modelContainer`
- `compile_ownership_member_ModelActor_modelContext`
- `compile_ownership_member_ModelContext_fetch`
- `compile_ownership_member_ModelContext_insert`
- `compile_ownership_member_Schema_init`
- `compile_ownership_type_FetchDescriptor`

The store witnesses in this list require the plugin only for their setup. They can check the
same store declarations using generic parameters constrained to `PersistentModel` or `ModelActor`.
The macro witnesses require actual compiler expansion and wait for `SwiftData/Macros`.

These witnesses also wait for declarations in `SwiftUI/FirstAppDeclarations` and the
associated declarations and macro expansion in `SwiftData/QueryDeclarations`:

- `compile_ownership_type_Query` — `Query` type and model macro.
- `compile_Query_init_transaction` — `SwiftUI.Transaction` and model macro.
- `compile_ownership_member_Query_init` — `SwiftUI.Transaction` and model macro.
- `compile_conformances_FirstApp` — `SwiftUI.DynamicProperty` and model macro.
- `compile_macro_Query` — `SwiftUI.View`, `SwiftUI.EmptyView`, model and query macros.

The witnesses remain public, with their oracle goldens, and are not skipped.

## Undocumented member

- `ModelConfiguration.name` has no documentation page of its own (404 on 2026-12-19). Its `api-docs`
  entry is the witness of the documented requirement `DataStoreConfiguration.name`; its availability on
  `ModelConfiguration` itself is not documented. See `docs/spec/SwiftData/FirstAppInventory.md`.
