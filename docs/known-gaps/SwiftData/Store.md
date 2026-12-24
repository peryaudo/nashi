<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/Store

The area covers a store held in memory ([memo](../../spec/SwiftData/Store.md)). What it leaves out:

## Declared, and trapping

- **A store on disk** is the area [SwiftData/StoreOnDisk](StoreOnDisk.md), with the configuration's `url`
  initializer and on-disk `url`. `ModelContainer.erase()`, `deleteAllData()`, group container and
  CloudKit storage trap in both areas.
- **Migration:** `Schema.init(versionedSchema:)`, constructing a container with a migration plan, `Schema.save(to:)`,
  `load(from:)`, `encodingVersion`, `schemaEncodingVersion`, the coding of the schema types, and
  `originalName` and `hashModifier` beyond being kept. `SchemaMigrationPlan` is declared without its
  requirements `schemas` and `stages`; `MigrationStage` is not declared.
- **History:** `ModelContext.fetchHistory(_:)`, `deleteHistory(_:)`, `author`, and attribute values kept
  after deletion. `HistoryDescriptor` and `HistoryTransaction` are declared without members.
- **Batched and bulk work:** `fetch(_:batchSize:)`, `fetchIdentifiers(_:batchSize:)`,
  `enumerate(_:batchSize:allowEscapingMutations:block:)`, prefetching and partial fetches. `FetchResultsCollection` is declared without its collection conformances,
  since its page names no member and no index type.
- **Schema metadata:** `Schema.Attribute.defaultValue` for an attribute
  manually created without default metadata.
- **Invalid configuration:** saving a model with no matching configuration
  terminates the process, as observed on the oracle. Insertion of a model
  absent from the container schema leaves it detached.
- **Undo:** `undoManager`, `processPendingChanges()`.
- **Notifications:** `willSave` and `didSave`.
- **Attribute options** other than `unique`, transformable values, entities built by hand
  (`Schema.Entity` initializers, `Schema.init(_:version:)` from entities), and model inheritance
  (`superentity`, `subentities`, `inheritedProperties`).
- **Debug text:** `debugDescription` of `ModelConfiguration`, `Schema`, `Schema.Attribute`,
  `Schema.Relationship`, `Schema.Entity` and both `Option` types. No page gives the text.
- **Members of the schema types outside the goal:** `Schema.Relationship.Option` (`unique`, equality,
  hashing) and `Schema.Entity.indices`.
- **Ordering two identifiers of one store and entity** when one was made by the documented factory and the
  other by a save (memo, "Additional oracle questions from implementation review").
- **Backing data of another type** than the one `createBackingData()` returns.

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

## Saves of two contexts with competing edits

The observed cases are matched; the rule is in the memo under
[Reconciliation of competing saves](../../spec/SwiftData/Store.md#reconciliation-of-competing-saves).

Not observed, and not claimed to match: competing edits of unpaired relationships, a deletion
against other changes than those probed, competing values of a unique attribute, and more than two
contexts.

## Open, not verified against the oracle

No probe records the following, and the set of probes of this area is closed. Each would need a new
probe and an oracle request.

- **One-to-one and many-to-many competing edits.** Two contexts point one model at different partners,
  or edit one many-to-many membership from both ends, and save in turn. To record: the second save's
  outcome and both sides of every partner in a third context. The target's to-one rule covers only a
  to-many inverse, so a one-to-one save leaves the partner the other context linked still referring to
  the moved model.
- **Reassignment of the held parent.** The first context moves a child and saves; the second assigns
  the child the parent it already holds and saves. To record, for optional and required references:
  the outcome, the stored child's parent and both parents' memberships. The target lets the second
  context's parent decide, as for a different parent; that answer is an extrapolation.
- **A save after `context_sequential_required_child_parent_fetch`.** After the fetch the held parent's
  array no longer shows the pending child. To record: whether the child is stored with its parent, and
  both parents' held and stored arrays. The target restores pending required inverse additions for save
  validation and storage, including after further membership edits. An explicitly removed required
  inverse still fails validation.
- **A child deletion under a parent whose name another context saved.** To record: the stored name for
  deletion alone, and for insertion plus deletion with an optional inverse.
  `context_sequential_required_child_insert_delete` stores the name the saving context held,
  whereas `context_sequential_required_child_parent_name` stores the other context's name. The rule
  that separates the two beyond these inputs is not known.

## Batch delete

The behavior is in the memo under [Batch delete](../../spec/SwiftData/Store.md#batch-delete), with the
cases no probe records under "Not probed". Model inheritance is missing, so `includeSubclasses` has nothing
to select.

## Probe status

All six surviving `actor_subscript_*` probes passed on the target. The two deleted-model value
reads were discarded after the oracle terminated when accessing the persisted
label of an invalidated model. The memo records this under "Ended the process"
in the model actor section.

`context_sequential_required_child_parent_fetch`, `context_sequential_required_child_insert_delete`,
`unique_sequential_required_parent_membership` and `context_model_known_identifier` passed on the target.

`relationship_required_one_to_one_reassign_optional` was discarded after
three oracle runs disagreed. Its behavior awaits a stable oracle observation.

`unique_duplicate_pending_required_sorted_after_failure` was also discarded
after three oracle runs disagreed. The reference variant was repaired to
record pending state before the fetch, and the spec memo records the stable
bounding observations after rollback and with the surviving target.

- Review finding open, not verified against the oracle: `Sources/SwiftData/ModelContext.swift`:933: ModelContext.rollback() on a context holding a saved, unchanged model whose row another context removed with delete(_:) and save(): whether the model stays attached.
- Review finding open, not verified against the oracle: `Sources/SwiftData/BatchDelete.swift`:22: ModelContext.delete(model:where:includeSubclasses:) while a pending insert holds a non-optional reference to a model that matches: what the call and the next save() do.
- Review finding open, not verified against the oracle: `Sources/SwiftData/BatchDelete.swift`:111: ModelContext.delete(_:) under the cascade rule on a held parent after another context saved a new child for it: whether the child is deleted at save().
- Review finding open, not verified against the oracle: `Sources/SwiftData/BatchDelete.swift`:111: ModelContext.save() of a pending or changed model with a non-optional reference under a noAction inverse, after another context removed the referenced model with delete(_:) and save(): whether the save succeeds and what is stored.
