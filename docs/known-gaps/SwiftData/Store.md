<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/Store

The area covers a store held in memory ([memo](../../spec/SwiftData/Store.md)). What it leaves out:

## Declared, and trapping

- **A store on disk:** a container with a configuration that is not in memory,
  the configuration's `url` initializer and on-disk `url`,
  `ModelContainer.erase()` and `deleteAllData()`, group container and CloudKit storage.
- **Migration:** `Schema.init(versionedSchema:)`, a container's `migrationPlan`, `Schema.save(to:)`,
  `load(from:)`, `encodingVersion`, `schemaEncodingVersion`, the coding of the schema types, and
  `originalName` and `hashModifier` beyond being kept. `SchemaMigrationPlan` is declared without its
  requirements `schemas` and `stages`; `MigrationStage` is not declared.
- **History:** `ModelContext.fetchHistory(_:)`, `deleteHistory(_:)`, `author`, and attribute values kept
  after deletion. `HistoryDescriptor` and `HistoryTransaction` are declared without members.
- **Batched and bulk work:** `fetch(_:batchSize:)`, `fetchIdentifiers(_:batchSize:)`,
  `enumerate(_:batchSize:allowEscapingMutations:block:)`, `delete(model:where:includeSubclasses:)`,
  prefetching and partial fetches. `FetchResultsCollection` is declared without its collection conformances,
  since its page names no member and no index type.
- **Identifier representation:** `PersistentIdentifier.init(from:)` and
  `encode(to:)`, and ordering of temporary identifiers.
- **Schema metadata:** `Schema.Relationship.originalName` when no original
  name was supplied, and `Schema.Attribute.defaultValue` for an attribute
  manually created without default metadata.
- **Invalid configuration:** saving a model with no matching configuration
  traps until observed. Insertion of a model absent from the container
  schema leaves it detached.
- **Undo:** `undoManager`, `processPendingChanges()`.
- **Notifications:** `willSave` and `didSave`.
- **Attribute options** other than `unique`, transformable values, entities built by hand
  (`Schema.Entity` initializers, `Schema.init(_:version:)` from entities), and model inheritance
  (`superentity`, `subentities`, `inheritedProperties`).

The bodies trap. A value that reaches such a feature by another way (a relationship with a count, a container
given a plan) must trap too.

## Not declared

- **Delete rules beyond the default:** `cascade`, `deny` and `noAction`, and the other conformances of
  `Schema.Relationship.DeleteRule`. An enum case has no body that could trap, so the cases wait for
  `SwiftData/DeleteRules`, with the enum's raw type, which no page gives.
- `ModelContext.NotificationKey`: its raw type and the text of its keys are not documented. The domain has to
  be recorded whole, one text for each case, when notifications are implemented.
- `Schema.Index`, `Schema.Unique`, `Schema.CompositeAttribute` and the macros `#Index` and `#Unique`.
- `DataStoreConfiguration.Store` and `validate()`, `DataStore`, `DefaultStore` and the other types of custom
  stores. `EditingState` is declared without members or `Identifiable`.
- The six members that date from iOS 27.0 (memo, "What the declarations say"): the oracle is iOS 26.2.

None of the types named here as missing has an `api-docs` entry yet, unless its area is in the memo's table.

## Undocumented

- The documentation does not give the condition under which `Array` conforms
  to `RelationshipCollection` (memo, U11). The oracle compiler identified the
  condition for Optional, and the metatype probes confirm it.
- `ModelConfiguration.name` has no page of its own: see
  [FirstAppInventory](FirstAppInventory.md#undocumented-member).

Autosave scheduling, unknown-identifier materialization, and relationship count
constraints remain outside the implemented runtime behavior.

All public Store probes passed on the target after implementation.
