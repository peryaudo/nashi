<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/Macros

The five existing public `SwiftData/FirstAppInventory` witnesses requiring Query
remain unedited and wait for the declarations in `SwiftData/QueryDeclarations`:

- `compile_ownership_type_Query`
- `compile_Query_init_transaction`
- `compile_ownership_member_Query_init`
- `compile_conformances_FirstApp`
- `compile_macro_Query`

`SwiftData/Store` owns persistent backing data, schema metadata, attribute and
relationship enforcement, persistent model identity (`PersistentModel.id`
and `PersistentIdentifier`), equality and hashing, and the model actor's
executor and context, and implements them for a store held in memory
([gaps](Store.md)).
