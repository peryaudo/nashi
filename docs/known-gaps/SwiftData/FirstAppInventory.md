<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/FirstAppInventory

The public compile witnesses have successful oracle goldens. This area is currently judged
on the Linux host, where the filtered build reports `no such module 'SwiftData'`. These 27 probes wait for
harness/first-app-modules, SwiftData/FirstAppDeclarations and SwiftData/Macros.
They remain public, with their original goldens, and are not skipped. The report records
their Linux compile status independently of oracle ownership evidence.

Probe IDs below are relative to this area.

- `compile_ownership_macro_Attribute`
- `compile_ownership_macro_ModelActor`
- `compile_ownership_macro_Model`
- `compile_ownership_macro_Relationship`
- `compile_ownership_macro_Transient`
- `compile_ownership_member_FetchDescriptor_init`
- `compile_ownership_member_ModelActor_modelContainer`
- `compile_ownership_member_ModelActor_modelContext`
- `compile_ownership_member_ModelConfiguration_init`
- `compile_ownership_member_ModelConfiguration_name`
- `compile_ownership_member_ModelContainer_configurations`
- `compile_ownership_member_ModelContainer_init`
- `compile_ownership_member_ModelContext_fetch`
- `compile_ownership_member_ModelContext_insert`
- `compile_ownership_member_Query_init`
- `compile_ownership_member_Schema_Version_init`
- `compile_ownership_member_Schema_init`
- `compile_ownership_member_mainContext`
- `compile_ownership_member_transaction`
- `compile_ownership_type_FetchDescriptor`
- `compile_ownership_type_ModelConfiguration`
- `compile_ownership_type_ModelContainer`
- `compile_ownership_type_ModelContext`
- `compile_ownership_type_PersistentModel`
- `compile_ownership_type_Query`
- `compile_ownership_type_Schema_Version`
- `compile_ownership_type_Schema`

## Undocumented member

- `ModelConfiguration.name` has no documentation page of its own (404 on 2026-12-19). Its `api-docs`
  entry is the witness of the documented requirement `DataStoreConfiguration.name`; its availability on
  `ModelConfiguration` itself is not documented. See `docs/spec/SwiftData/FirstAppInventory.md`.
