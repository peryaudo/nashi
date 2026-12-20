<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/FirstAppInventory

All 48 public compile witnesses have successful oracle goldens. The filtered Linux run
reports 48 FAIL with build errors (`no such module 'SwiftData'`). The SwiftData module source
also has no SwiftData declarations yet. All of these probes wait for the module to resolve
in the filtered build and for `SwiftData/FirstAppDeclarations`. Probes using model or actor
macros also wait for `SwiftData/Macros`, and those using `@Query` need its expansion from
`SwiftData/Query`.
They remain public, with their oracle goldens, and are not skipped. The report records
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

## Additional signature witnesses

- `compile_DataStoreConfiguration_name` — configuration protocol and its `name` requirement.
- `compile_FetchDescriptor_init_arguments` — descriptor initializer and model macro.
- `compile_ModelConfiguration_init_arguments` — configuration initializer and its argument types.
- `compile_ModelContainer_configurations` — container and configuration declarations.
- `compile_ModelContainer_init_dataStoreConfigurations` — container initializer and configuration protocol.
- `compile_ModelContainer_init_migrationPlan` — container initializer and migration plan protocol.
- `compile_ModelContainer_mainContext` — container and context declarations.
- `compile_ModelContext_fetch` — context, descriptor and model macro.
- `compile_ModelContext_insert` — context and model macro.
- `compile_ModelContext_transaction` — context transaction declaration.
- `compile_Query_init_transaction` — query initializer and model macro.
- `compile_Schema_Attribute_Option_unique` — schema attribute option declaration.
- `compile_Schema_Version_init` — schema version initializer.
- `compile_Schema_init_types` — schema initializer and its argument types.
- `compile_conformances_FirstApp` — configuration and query conformances, and model macro.
- `compile_default_argument_values` — schema delete rule and configuration option declarations.
- `compile_macro_Attribute_arguments` — model and attribute macros and their argument declarations.
- `compile_macro_Query` — model and query macros and query type declaration.
- `compile_macro_Relationship_arguments` — model and relationship macros and their argument declarations.
- `compile_type_ModelActor` — model actor protocol declaration.
- `compile_types_named_in_declarations` — schema and configuration nested types and store protocols.

## Undocumented member

- `ModelConfiguration.name` has no documentation page of its own (404 on 2026-12-19). Its `api-docs`
  entry is the witness of the documented requirement `DataStoreConfiguration.name`; its availability on
  `ModelConfiguration` itself is not documented. See `docs/spec/SwiftData/FirstAppInventory.md`.
