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
  `enumerate(_:batchSize:allowEscapingMutations:block:)`, `delete(model:where:includeSubclasses:)`,
  prefetching and partial fetches. `FetchResultsCollection` is declared without its collection conformances,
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

The area is required to match for one writer at a time. Two contexts that changed the same models or
the same relationship before either saved are outside it. The probes below hold what the oracle
records of such saves; they stay unchanged with their goldens, may fail on the target and get no
further probes here. `SwiftData/StoreConcurrentContexts` takes up the rule of reconciliation. The
memo gives the answers in more detail under its headings on cross-context changes.

| Probe (`context_` + name) | What the oracle records |
|---|---|
| `disjoint_changes` | the later save succeeds and stores its whole attribute snapshot; the other context's change to another property is lost |
| `attribute_relationship_changes`, `relationship_attribute_changes` | the later save succeeds; both children are related in either order; the stored name is the one the later context held, stale or not |
| `update_deleted` | the later save succeeds; the deleted record does not come back |
| `concurrent_append_optional`, `concurrent_to_one_optional` | the later save succeeds and its membership is stored; the other context's child stays, with a nil parent |
| `concurrent_append_required` | the later save throws NSCocoaErrorDomain 1570; the first save stands |
| `concurrent_to_one_required` | the later save succeeds; both children are stored with their parent |
| `stale_append_after_move`, `stale_to_one_after_move` | the later save succeeds; the moved child is back with its original parent |
| `stale_append_after_removal` | the later save succeeds; the removed membership is back |
| `stale_append_after_deletion` | the later save succeeds; the deleted child does not come back |
| `required_remove_after_append`, `required_remove_before_append`, `required_remove_after_remote_move`, `required_remove_after_remote_delete` | the save of the removal throws `SwiftDataError.modelValidationFailure`; the other context's save stands |
| `concurrent_move_optional`, `concurrent_move_required` | the later save succeeds; the child is stored under its parent of the later save only |
| `concurrent_move_then_clear` | the later save succeeds; the child is stored without a parent, and no parent lists it |

`make conform FILTER=SwiftData/Store` judged the target: 221/224 public probes
passed and three failed. All the judged one-writer probes
and all competing-edit probes in the table except the following three passed.
The judge reported these differences in the fresh reader's `storedMembership`:

| Probe | Target answer at the reported mismatch | Oracle answer |
|---|---|---|
| `context_concurrent_move_optional` | the parent with code 2 lists one child | zero children |
| `context_concurrent_move_required` | the parent with code 2 lists one child | zero children |
| `context_concurrent_move_then_clear` | the parent with code 2 lists one child | zero children |

All three differences occur at `storedMembership[1]`. The judge reported the
first difference in each probe; subsequent values have not been verified.

Not observed: competing edits of one-to-one, many-to-many or unpaired relationships, a deletion
against other changes than those above, competing values of a unique attribute, and more than two
contexts.

## Open, without a probe

The set of probes of this area is closed. These points are open for
`SwiftData/StoreConcurrentContexts`; the memo gives their inputs under "Not probed".

- After `context_sequential_required_child_parent_fetch` the held parent's array no longer shows the
  pending child. The target restores pending required inverse additions for save validation and storage,
  including after further membership edits. An explicitly removed required inverse still fails validation.
  No probe saves from that state, so the oracle's held membership after the save remains open.
- `context_sequential_required_child_insert_delete` stores the parent name the saving context held,
  overwriting the one another context saved before, whereas `context_sequential_required_child_parent_name`
  stores the other context's name. The rule that separates the two beyond these inputs is not known.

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
