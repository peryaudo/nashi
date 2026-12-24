<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftData/Store

The store of SwiftData, as far as it is held in memory: schema, configuration, container, context,
fetch, save, uniqueness, relationships with an inverse, and the model actor. The macros are
`SwiftData/Macros`, `@Query` is `SwiftData/Query`. The public oracle observations used by the implementation are recorded below.

## Sources

Read 2026-12-19 from developer.apple.com (the JSON form of the reference pages, one page a second). Each
symbol's page is the `url` of its entry in `api-docs/SwiftData.json`. Cited below, under
https://developer.apple.com/documentation/swiftdata unless a full address is given:

| Tag | Page |
|---|---|
| [X] | https://developer.apple.com/documentation/swiftdata/modelcontext |
| [Xi] | https://developer.apple.com/documentation/swiftdata/modelcontext/insert(_:) |
| [Xd] | https://developer.apple.com/documentation/swiftdata/modelcontext/delete(_:) |
| [Xm] | https://developer.apple.com/documentation/swiftdata/modelcontext/model(for:) |
| [Xr] | https://developer.apple.com/documentation/swiftdata/modelcontext/registeredmodel(for:) |
| [Xa] | https://developer.apple.com/documentation/swiftdata/modelcontext/autosaveenabled |
| [Xs] | https://developer.apple.com/documentation/swiftdata/modelcontext/save() |
| [Xt] | https://developer.apple.com/documentation/swiftdata/modelcontext/transaction(block:) |
| [Xb] | https://developer.apple.com/documentation/swiftdata/modelcontext/rollback() |
| [Xf] | https://developer.apple.com/documentation/swiftdata/modelcontext/fetch(_:) |
| [FD] | https://developer.apple.com/documentation/swiftdata/fetchdescriptor (and the pages of its properties) |
| [C] | https://developer.apple.com/documentation/swiftdata/modelcontainer (and the pages of its members) |
| [MC] | https://developer.apple.com/documentation/swiftdata/modelconfiguration (and the pages of its members) |
| [V] | https://developer.apple.com/documentation/swiftdata/schema/version-swift.struct (and the pages of its members) |
| [PM] | https://developer.apple.com/documentation/swiftdata/persistentmodel |
| [PI] | https://developer.apple.com/documentation/swiftdata/persistentidentifier |
| [BD] | https://developer.apple.com/documentation/swiftdata/backingdata |
| [RC] | https://developer.apple.com/documentation/swiftdata/relationshipcollection |
| [Arr] | https://developer.apple.com/documentation/swift/array and https://developer.apple.com/documentation/swift/optional |
| [uniq] | https://developer.apple.com/documentation/swiftdata/schema/attribute/option/unique |
| [R] | https://developer.apple.com/documentation/swiftdata/relationship(_:deleterule:minimummodelcount:maximummodelcount:originalname:inverse:hashmodifier:) |
| [Rel] | https://developer.apple.com/documentation/swiftdata/defining-data-relationships-with-enumerations-and-model-classes |
| [Pre] | https://developer.apple.com/documentation/swiftdata/preserving-your-apps-model-data-across-launches |
| [Srv] | https://developer.apple.com/documentation/swiftdata/maintaining-a-local-copy-of-server-data |
| [MA] | https://developer.apple.com/documentation/swiftdata/modelactor (and the pages of its members) |
| [mMA] | https://developer.apple.com/documentation/swiftdata/modelactor() |
| [W1] | https://developer.apple.com/videos/play/wwdc2023/10195/ (Model your schema with SwiftData) |
| [W2] | https://developer.apple.com/videos/play/wwdc2023/10196/ (Dive deeper into SwiftData) |

[W1] and [W2] were read through a summary of the page's transcript, so a claim that rests on them alone
is also listed under "Unspecified".

## Scope

Implemented and probed in this area: what the sections "Documented behavior" and "Unspecified" name.
Every other member of a type the area owns is declared and traps; the list is in
[the gaps file](../../known-gaps/SwiftData/Store.md).

Each context saves or rolls back on its own, another context sees what was saved, and the inverse
of a relationship is kept within a context. How a save reconciles with what another context saved
since the saving context read it is stated under
[Reconciliation of competing saves](#reconciliation-of-competing-saves), as far as it was observed.

The area owns, and `api-docs` has whole: `Schema`, `Schema.Version`, `Schema.Attribute` and its `Option`,
`Schema.Relationship` and its `Option`, `Schema.Entity`, `Schema.PropertyMetadata`, `SchemaProperty`,
`ModelConfiguration` with `GroupContainer` and `CloudKitDatabase`, `ModelContainer`, `ModelContext`,
`FetchDescriptor`, `PersistentModel`, `PersistentIdentifier` with `ID`, `BackingData`,
`RelationshipCollection`, `ModelActor`, `ModelExecutor`, `SerialModelExecutor`,
`DefaultSerialModelExecutor` and `SwiftDataError`.

Types that the signatures name but another area implements have their entries under that area, which is
listed nowhere yet (`DECISIONS.md`, 2026-12-14, the decision on which area owns which entries):

| Area | Types |
|---|---|
| `SwiftData/DeleteRules` | `Schema.Relationship.DeleteRule` (`nullify` alone is declared) |
| `SwiftData/Migration` | `SchemaMigrationPlan`, `VersionedSchema` |
| `SwiftData/History` | `HistoryDescriptor`, `HistoryTransaction` |
| `SwiftData/DataStore` | `DataStoreConfiguration`, `EditingState` |
| `SwiftData/BatchedFetch` | `FetchResultsCollection` |

## What the declarations say

- Availability is iOS 17.0 except: `PersistentIdentifier` and its members iOS 16.0 (its inventory entry
  said 17.0 and is corrected); `Schema.entity(for:)`, `Schema.entityName(for:)`, the members of history
  and data stores, `erase()` iOS 18.0; `PersistentModel.Root` and the variadic
  `Schema.init(_:version:)` iOS 26.0.
- Six entries date from iOS 27.0, later than the oracle's iOS 26.2, and are not declared:
  `PersistentIdentifier.isTemporary`, `ModelContainer.configurationName(forStoreIdentifier:)`,
  `ModelContainer.storeIdentifier(forConfigurationNamed:)`, `Schema.Attribute.isCodable`,
  `Schema.Attribute.Option.codable` and `SwiftDataError.unknownDataStoreSchema`.
- `ModelContainer.deleteAllData()` is deprecated; `erase()` is the later call.
- Requirements, as the pages mark them. `PersistentModel`: `init(backingData:)`, `schemaMetadata`,
  `persistentBackingData`, `Root` (defaulted to `Self`); all its other members are extension members [PM].
  `ModelActor`: `modelContainer` and `modelExecutor`; `modelContext`, `unownedExecutor` and the subscript
  are extension members [MA]. `SchemaProperty`: all eight, with default implementations of `isAttribute`,
  `isOptional`, `isRelationship` and `isTransient`. `BackingData`: all.
- A stored constant of the documentation (`let`) is declared as a read-only property, since a declared
  body may only trap. An implementation may make it a constant again.
- `BackingData` has `getValue(forKey:)` and `setValue(forKey:to:)` in five forms each, chosen by the value:
  a model, an optional model, a collection of models, a `Codable` value, and a collection of models that
  is itself `Codable` [BD]. `PersistentModel` repeats them.
- `Array` and `Optional` conform to `RelationshipCollection` [Arr]; the condition is not documented (U11).

### What the implementation has to add

- **D1.** `PersistentModel.createBackingData()` returns `some BackingData<P>`. A body that only traps gives
  the compiler no underlying type, so the entry exists and the declaration does not. The implementation
  adds it with its own concrete type, which stays non-public.
- **D2.** `@Model` must now generate the three requirements named above, and `@ModelActor` must generate
  `modelContainer`, `modelExecutor` and an initializer [mMA]. The requirements have no defaults, as the
  documentation gives none, so a `@Model` class does not compile on the target until the macro does so.
- **D3.** A public helper that an expansion calls must be a documented symbol. The documented ones are
  `createBackingData()`, `getValue(forKey:)`, `setValue(forKey:to:)`, `persistentBackingData`,
  `Schema.PropertyMetadata.init(name:keypath:defaultValue:metadata:)`, the initializers of
  `Schema.Attribute` and `Schema.Relationship`, and `DefaultSerialModelExecutor.init(modelContext:)`.
- **D4.** What the area does not implement must trap and not pass silently: in particular a container whose
  configuration is not in memory, one given a migration plan, and a relationship constraint it does not
  enforce.

## Documented behavior

### Schema

- A version has a major, minor and patch part, none negative. Versions order by the precedence of semantic
  versioning, and have a textual description whose form is not given [V] (U1).
- A schema built from types has version 1.0.0 unless one is given. The container's `schema` is the one
  passed to its initializer [C].
- A schema finds related model types from the types it is given [W2] (U2).
- A model's stored properties become attributes when their type is a basic value or `Codable`, and
  relationships when it is a model or a collection of models [Pre].

### Configuration and container

- `isStoredInMemoryOnly` is false by default, and true makes storage last only as long as the process
  holds it; `allowsSave` is true by default and says whether the storage can be written [MC].
- A container has at least one configuration. With none given it makes one from the entitlements and the
  type's defaults [C].
- `mainContext` is bound to the main actor, and autosave is on for it; a context made by
  `ModelContext(container)` has autosave off and gives back that container [C] [Xa] [X].

### Context

- An inserted model has a temporary identifier until the first save that includes it, then a permanent
  one. `rollback()` before that save drops the model [Xi].
- Inserting the root of a graph of related models inserts the rest, also when some are already known [X].
- `hasChanges` is true while there is unsaved work [X]. `insertedModelsArray`, `changedModelsArray` and
  `deletedModelsArray` hold what the next save writes, changes and removes.
- `save()` writes the pending inserts, changes and deletes [Xs]. `transaction(block:)` runs its closure
  and then does the same [Xt].
- `delete(_:)` takes effect at the next save. The oracle also retains an
  unsaved deleted model in the context until save (U10 below), when it is
  dropped [Xd].
- `rollback()` drops pending inserts and deletes and returns changed models to the last committed state [Xb].
- `registeredModel(for:)` gives nil for an identifier the context does not know [Xr]. `model(for:)` gives,
  for such an identifier, an unsaved model that carries it [Xm].

### Fetch

- Without a predicate all models of the type match; with no match the result is empty [Xf] [FD].
- Sort descriptors apply in the order of the array. `fetchLimit` is nil by default and nil means no limit.
  `fetchOffset` skips that many matches, and an offset at or past the end gives nothing; its type is
  optional and its documented default is 0 (U7). Limit and offset combine [FD].
- `includePendingChanges` is true by default: unsaved changes take part in the match. False matches the
  persisted state [FD].
- `fetchCount(_:)` gives the number of matches, `fetchIdentifiers(_:)` their identifiers.

### Uniqueness

- No two models of a type have the same value of a `.unique` attribute [uniq].
- Inserting a model whose unique value exists updates the stored one and is no error [Srv] [W1]. Which
  object remains and when the replacement happens is not documented (U8).

### Relationships

- `inverse` names the property on the other model that forms the other side [R] [Rel].
- The default delete rule is `nullify`: deleting a model clears the references to it and keeps the
  related models [Rel].
- Both counts default to 0. They are enforced for an optional property only when it is not nil [R].

### Model actor

- The actor's context serializes its work; code uses `modelContext` and not the executor's [MA].
- The subscript gives the model of an identifier as the asked type, or nil.
- `unownedExecutor` is a reference to the actor's model executor, so the executor runs the actor's jobs.

### Batch delete

The page of `delete(model:where:includeSubclasses:)` says the matching models, or every model of the
type, leave persistent storage during the next save
(https://developer.apple.com/documentation/swiftdata/modelcontext/delete(model:where:includesubclasses:),
read 2026-12-23). **The simulator contradicts the timing:** the call itself removes them. The goldens
of the public probes, named here without `batch_delete_`, record:

- The rows are gone at the call, in this and in a second context, without a save and after a rollback
  (`predicate_save`, `all_save`, `predicate_rollback`, `all_rollback`, `autosave_off_reader`). The
  context's `hasChanges` and `deletedModelsArray` do not change, and a held model is not marked deleted and
  stays attached, also after rollback. A `@Query` view lists the remaining rows at once (`query_listing`).
- The stored values decide the match. A pending insert stays; a saved model changed out of the match is
  removed and stays in fetches that include pending changes until the save; one changed into the match stays
  (`pending_insert_match`, `changed_out_of_match`, `changed_into_match`). A row another context saved is
  removed (`other_context_insert`). No match and an empty store are no error (`no_match`, `empty_store`).
- Under `nullify`, a stored reference to a removed model is cleared when the pair has an inverse
  (`to_many_parents`, `to_one_pair`) and kept when it has none (`unpaired_reference`).
- The call throws `NSCocoaErrorDomain` 134050 and removes nothing when it would clear a surviving row's
  reference held in a property that is not optional: a required to-one (`required_reference`) or a to-many
  array (`to_many_children`). A many-to-many pair is cleared without an error (`many_to_many`). No match and
  nothing stored are no error (`refusal_no_match`, `refusal_empty_store`).
- `cascade` removes the related rows, also through two levels and through a required reference
  (`cascade_saved`, `cascade_chain`, `cascade_chain_required`). `noAction` leaves their references to the
  removed model (`no_action_saved`); the target lets later saves keep such a link. `deny` throws 134060 even while nothing is stored, and also on a type
  reached only by `cascade` (`deny_saved`, `deny_pending`, `cascade_chain_denied`).
- `includeSubclasses` false removes the same rows as true on a schema without subclasses (`subclass_flag`).

### Delete rules

The rules are named on
https://developer.apple.com/documentation/swiftdata/schema/relationship/deleterule-swift.enum (read
2026-12-23). `delete(_:)` under `cascade` marks the related models, saved or pending, deleted at the call.
Under `deny` and `noAction` it behaves as under `nullify`, which the simulator shows although the page
says `deny` refuses (the `single` halves of `cascade_saved`, `cascade_pending`, `deny_saved`,
`deny_pending`, `no_action_saved`, `no_action_pending`, `cascade_chain_denied`).

## Unspecified: confirm with a probe

Rules for all of these: one in-memory container per case with a configuration name of its own; autosave off
unless the case is about it; never record an identifier, a URL or a hash, only comparisons of them; sort every
fetch whose order is not the subject; record a thrown error as its type and, for `SwiftDataError`, which of
the documented constants it equals.

- **U1. Version.** Description of (1,0,0), (0,0,0), (1,2,3), (10,20,30): three parts joined by points, or
  another form. `<` over the pairs (1,9,9)/(2,0,0), (1,2,0)/(1,10,0), (1,0,1)/(1,0,2) and equal versions: part
  by part as numbers, or as text.
- **U2. Schema contents.** For two models joined by a relationship, the sorted names of `entities` when both
  types are passed and when only one is: whether the second is found. `entitiesByName` keys, `version` by
  default and when (2,1,0) is passed, `entityName(for:)`.
- **U3. Entity contents.** For a model with a plain, an optional, a `.unique`, a `@Transient` and a to-many
  property: sorted names of `attributes`, `relationships`, `storedProperties`; `uniquenessConstraints`; for
  each property `isOptional`, `isUnique`, `isTransient`, `isAttribute`, `isRelationship`; for the
  relationship `destination`, `inverseName`, `isToOneRelationship`, `minimumModelCount`,
  `maximumModelCount`. Tells whether a transient property is in the entity and whether an inverse found by
  inference is written there.
- **U4. Configuration.** `name` for nil, "" and "stub", each by the six-argument initializer and by
  `init(isStoredInMemoryOnly:)`: empty, "default" or the text given. `isStoredInMemoryOnly`, `allowsSave`,
  and `schema == nil`. `url.path` for an in-memory configuration may hold a path of the machine: record only
  whether it equals "/dev/null" and its last component. Equality of two configurations with equal arguments
  and with a different name. The type of `id`, as text, and whether it equals `name`: no page gives it, so
  the runtime and compile probes below establish the conformance to `Identifiable` and its URL identifier.
- **U5. Container.** `configurations.count` and the names for one and two in-memory configurations;
  `container.schema === schema`; `mainContext === mainContext` on two reads; `autosaveEnabled` of both kinds
  of context; `context.container === container`; `==` of a container, and of a context, with itself and with
  another. Two containers made from equal in-memory configurations: whether a model saved in one is
  fetched in the other. Two configurations of the same name in one container: an error or not, and which.
  A type that is not in the schema: what `insert` followed by `save`, and a fetch, do (bounded separately:
  the process may end).
- **U6. Life of an insert.** Read `hasChanges`, the counts of the three arrays, `fetchCount` with and without
  pending changes, `model.modelContext === context`, `model.hasChanges` and `model.isDeleted` at: before
  insert, after insert, after save, after a property change, after setting a property to the value it has,
  after save, after delete, after save. Whether `persistentModelID` before and after the first save are
  equal; whether `storeIdentifier` is nil before and after; `entityName`; whether an identifier read before
  the save still finds the model by `registeredModel(for:)`. Inserting the same model twice.
- **U7. Fetch.** Five models with equal sort keys in two of them. Order for one and two descriptors, forward
  and reverse; nil values in an optional key, first or last in each direction; text keys "a", "B", "é", "10",
  "2" with the default comparison and with `.lexical`. Limit 0, 2 and above the count; offset 0, 1, the count,
  above it; both together; the default of `fetchOffset`, nil or 0. Whether `fetchCount` heeds limit and
  offset. Identity: two fetches give the same object, and the object is the one inserted.
- **U7a. Predicates on the store.** The forms of `docs/spec/Foundation/Predicate.md` (equality with a
  captured value, `localizedStandardContains`, an optional array captured and `contains`, conditional
  `if`/`else`), each over saved models and again over unsaved ones, against the same predicate evaluated in
  memory on an array. Also a to-many property's `isEmpty` and `contains(where:)`. The first-app forms first.
  A form the store refuses: the error, and whether it is refused also when only unsaved models exist.
- **U7b. Pending changes.** One saved model changed without a save so that it starts, and one so that it
  stops, matching; one unsaved and one deleted model: results with `includePendingChanges` true and false,
  and the property values seen on the models the second fetch gives.
- **U8. Uniqueness.** Models with a unique `code` and a plain `value`. (a) Insert A(1), save, insert B(1), and
  read before and after the save: `fetchCount`, the values fetched, which of A and B (by `===`) is fetched,
  each one's `modelContext == nil`, `isDeleted` and own `value`, and the identifier's equality with A's old
  one. (b) Both inserted before one save, in both orders: which values win. (c) B saved from a second context:
  what the first context's A and a new fetch there show. (d) A property changed so that it collides: error or
  merge. (e) B with a nil optional or an empty to-many where A had a value: overwritten or kept. (f) A with
  related models and a B without them: what becomes of them. (g) Two unique attributes that collide with two
  different models.
- **U9. Relationships.** A parent with `@Relationship(inverse:)` to a to-many of children with an optional
  parent. Set the child's parent, or append to the parent's array, and read the other side: before either is
  inserted, after insert without save, after save. Insert the parent alone and count the children; insert a
  child alone and count the parents. Remove a child from the array; move a child to a second parent; append
  the same child twice. Order of the array as appended and, after a save, in a second context: compare as a
  set and record only whether the order was kept, since a varying order is no golden. The same without
  `@Relationship` on either side: whether the inverse is inferred. Delete the parent with the default rule:
  the child's parent before and after the save, and the children's count.
- **U10. Transaction, rollback, delete.** `hasChanges` after `transaction`; whether work pending before the
  call is written too; a closure that throws: which error leaves the call, and whether the inserts made in
  the closure, and those made before it, are dropped, pending or saved; a transaction in a transaction.
  `rollback` after an insert, a change and a delete each: counts, property values, `modelContext`. A save
  with `allowsSave` false: the error. Autosave of `mainContext`: after an insert and one turn of the run loop,
  `hasChanges` and what a second context fetches; only a case whose answer does not vary is kept.
- **U11. `RelationshipCollection`.** A compile probe passes `[Model]` and `[Model]?` to a generic function
  over `RelationshipCollection` and assigns `PersistentElement.self` to `Model.Type`; a second records
  whether `Model?` and `Set<Model>` are accepted, each in a probe of its own since a refusal does not build.
  The oracle compiler confirms that Optional conforms where Wrapped is a Sequence whose
  Element conforms to PersistentModel. A plain optional model and Set<Model> are
  rejected by the compiler. The repaired cases use dynamic metatype conformance
  checks, with positive controls, and compile-check an optional Set<Model>.
- **U12. Model actor.** From an actor made with the generated `init(modelContainer:)`: `modelContainer ===`
  the one given; `modelContext` the same object on two reads, different from `mainContext` and equal to the
  executor's; `autosaveEnabled`; `Thread.isMainThread` in an isolated method, for an actor made on the main
  actor and one made in a detached task; the subscript for a known identifier, for one of another type, and
  for one deleted. Insert and save in the actor, then fetch in `mainContext`: the count, and the value of a
  model the main context already held and has not fetched again, and after it fetches.
- **U13. Two contexts.** A save in one, then in the other: a new fetch, the property values of a model held
  from before, and which value stays when both changed the same property and both save (error or last one).
- **U14. Model identity.** `==` and hash equality of a model with itself and of the same record fetched in
  two contexts; of two unsaved models with equal values; `id == persistentModelID`; a model used as the key of
  a set from before to after its first save, whether it is still found.
- **U15. Value kinds.** One model with `Bool`, `Int`, `Int64`, `Double`, `Float`, `String`, `Date`, `Data`,
  `UUID`, `URL`, `Decimal`, an optional of each, `[String]`, a `Codable` structure and a `Codable` enumeration
  with raw values: save, then read from a second context, and record equality with what was written, for
  ordinary and extreme values (empty, the largest integers, -0.0, infinity; NaN in a case of its own).

Ended processes are recorded only as such, with the precondition and the probe pair that bounds it.

## Order of work for the probes

The first app needs, in this order: U7 and U7a, U8 (a) and (b), U9, U12, U10's plain transaction, U5, U4. Every
current entry of the area also needs a compile probe, or `tools/api-docs-check` refuses the area when it is
listed. Entries of one type may share a probe. The probes of members that the target does not implement
only type-check them, within closures that are never called.

## Not probed

Batch delete: `includeSubclasses` on a schema with model inheritance, which the target lacks. Also
not probed, with what the target does:

- A `deny` rule with a predicate that matches nothing while rows are stored, or whose relationship is
  empty: it throws, since `deny` is judged on the types before any row.
- A store that does not allow saving: the failure a save gives.

- Negative fetchLimit and fetchOffset with pending changes, and with fetchCount:
  observe each separately on a bounded data set, including the error domain and
  code if the request throws.

- A save after the fetch of `context_sequential_required_child_parent_fetch`,
  which emptied the held parent's array while the inserted child was pending:
  whether the child is stored with its parent, and what both arrays then hold.
- An insertion and a deletion of children under one parent whose name another
  context saved, with the deletion alone, and with an optional inverse: which
  name is stored.
- The variants listed under "Unspecified" beyond the observations below remain unprobed.
- Competing saves of a one-to-one or many-to-many relationship: two contexts point one model at
  different partners, or edit the same to-many membership from both ends; record the second save's
  outcome and both sides of every partner in a third context.
- A to-one reference assigned again, after another context moved the model and saved, to the parent
  the context already holds: record the second save's outcome, the model's stored parent and both
  parents' memberships.
- Whether two in-memory containers alive at once can disturb each other in a probe process; U5's pair of
  containers with equal configurations settles it and should be recorded first.
- Constraint counts of relationships (`minimumModelCount`, `maximumModelCount`): a to-many with a minimum of 1
  saved empty and with a maximum of 2 saved with three, recording the error and the state after it.

## Public probe coverage

Public probes now exercise versions, schema and entity metadata, configuration values,
container and context identity and isolation, insert lifecycle, sorted and paginated
fetches, saved and pending predicates, pending updates and deletions, uniqueness on
separate and shared saves, inverse updates and default deletion, transactions and
rollback, model identity, context visibility, the model actor and a value-kind
round trip. Compile probes reference the current declarations, including the
members outside the runtime implementation scope. The holdout set samples fetch
predicates and windows, uniqueness replacement, inverse maintenance, transactions, model identity, rollback and pending
changes with other inputs. The public goldens now record the observations below.

The remaining variants within U4–U12 and U15 include invalid-schema cases, additional unique-collision cases, actor subscript
runtime behavior, autosave timing, and additional value-kind boundary and optional
cases. No claim about their answers is made here.

Further public cases cover configurations with partitioned schemas and duplicate
names, nil and string sort keys, uniqueness across contexts and on property
mutation, an inferred inverse, a read-only save and a nested transaction.

Two additional U13 public cases isolate one-writer-at-a-time use. In
`context_sequential_updates`, a second context reads a saved record, changes it
and saves. The first context refetches before making a further change and saving;
a fresh context records both property values and identifier equality. In
`relationship_sequential_contexts`, a second context fetches both endpoints of a
saved relationship, moves the child to another parent, and saves. The probe
records inverse identity within the editing context and membership and inverse
identity in a fresh context. The holdout set also samples sequential attribute
updates after refetch with other inputs.

Their goldens record the following. In `context_sequential_updates` the first
context, after its refetch, holds the second context's label; its own further
change saves, and a fresh context reads one row with both changes and the
original identifier. In `relationship_sequential_contexts` the moved child is
listed by the second parent alone, in the editing context and in a fresh one,
and its inverse is that parent in both.

## Oracle repair

The oracle compiler rejects `ModelContext.debugDescription` as a member of
`ModelContext`. Its inventory entry and compile reference were removed. The
model macro requires the qualified enum case `Choice.second` in a property
initializer, as reported by the compiler.

When two models with the same unique value are inserted before a shared save,
the oracle's three runs did not agree on which value survived. The original
case was quarantined and discarded. A replacement observes the unique keys
and whether each survivor carries one of the inserted values.

### Ended the process

`fetch_window` called `ModelContext.fetchCount(_:)` on a context holding five
saved rows, with no pending changes, a sorted `FetchDescriptor<Row>`,
`fetchLimit = 0` and a positive offset. The oracle reported that the count
request requires a limit when an offset is present, then ended the process.
For counting, avoid a positive offset without a positive limit. The repaired
probe records the fetch window at these inputs, and counts at zero offset or
with positive limits (including the nearest offset of one).


## Public oracle observations

- U1: `version_components` records numeric tuple precedence and dotted descriptions.
- U2: `schema_entities` records both related entities even when only the root
  is supplied, and default version 1.0.0.
- U3: `entity_metadata` records that transients are excluded, optional
  attributes and to-one relationships are optional, and uniqueness is listed
  for the unique attribute. Stored property records follow declaration order
  in this case. All listed properties report `isTransient` false. Both relationship
  properties report `isUnique` and `isRelationship` false despite appearing in relationships. To-one counts
  are nil, and the to-many counts are zero.
- U4: `configuration_values` records default name "default", preserves an
  empty supplied name, leaves schema nil and uses /dev/null in memory.
- U5: `container_context`, `container_isolation`, and
  `container_configurations` record identity, separate stores, autosave
  defaults and partition counts. `container_duplicate_name` permits two
  configurations with the same name and different schemas.
- U6: `insert_lifecycle` records a changed identifier on save, registration
  only under the new identifier, and a detached model after deletion.
  Assigning the same value still marks a model changed.
- U7: `fetch_window` records nil default limit, zero default offset, zero
  limit meaning unlimited, and count respecting the window. `sort_optional`
  places nil keys first ascending and last descending. `sort_strings`
  records natural, case-insensitive ordering by default and lexical ordering
  when requested. `fetch_pending` matches stored values when pending changes
  are excluded, and returns stored property values for a changed model that no
  longer matches. `fetch_excluding_pending_identity` confirms the original
  registered instances are returned and refreshed, while the changed flags and
  membership in changedModelsArray remain.
- U7a: `predicate_conditional`, `predicate_localized`,
  `predicate_optional_array`, and `predicate_relationship` record agreement
  with in-memory predicate evaluation for their tested expressions.
- U8: `unique_replace` records both objects before save and the existing
  object's identity and new values afterward; the incoming object remains
  attached. `unique_cross_context` records a stale held value until refetch.
  `unique_modify_collision` records a successful save and the
  existing model's label surviving. `unique_shared_commit` records one value per
  unique key, without specifying which competing value survives.
- U9: `relationship_inverse` and `relationship_inferred` record both inverse
  directions before insertion. `relationship_move` records removal from the
  previous owner and deduplication. `relationship_nullify` records a reference
  cleared after saving a deletion.
- U10: `transaction_throw` records the original error and both pending inserts
  remaining unsaved. `transaction_nested` records that the inner transaction
  saves pending work. `read_only_save` records SwiftDataError in the outer
  catch. The matching source digest establishes that the throw occurs before
  the inner save call, during container initialization. The documentation
  describes configuration read-only behavior through allowsSave, but the
  simulator refuses this in-memory configuration at initialization.
  `read_only_container_error` identifies .loadIssueModelContainer.
  `rollback_changes` records restored values and detached unsaved inserts.
- U12: `actor_context` records a stable executor context with autosave off
  and visibility of the actor's save in the main context.
- U13: `context_visibility` records stale held values until fetch and retained
  object identity on refetch.
- U14: `model_identity` records distinct object equality across contexts,
  identical hashes for the same saved record, and a stable set membership
  through the first save. It also records `id == persistentModelID` as true,
  both before insertion and after the first save; see
  [Identity of a model](#identity-of-a-model).
- U15: `value_roundtrip` records value equality on fetch from a second
  context, with negative zero becoming positive zero.

### Identity of a model

[`id`](https://developer.apple.com/documentation/swiftdata/persistentmodel/id) and
[`persistentModelID`](https://developer.apple.com/documentation/swiftdata/persistentmodel/persistentmodelid)
are both documented as read-only properties of type `PersistentIdentifier`; their pages (read
2026-12-20) say nothing of how the two relate. For a model without an `id` of its own that was never
inserted, the goldens settle it:

| Fact | Source |
|---|---|
| `id` equals `persistentModelID` | `model_identity`, key `before`, third value; key `after` gives the same once saved |
| a second read gives an equal identifier | `insert_lifecycle`, key `initial.id`, first value: `persistentModelID` read again equals the one read first. `inserted.id` gives the same after insertion |
| two models have different identifiers | `identifier_temporary_order`, key `distinct`, for `persistentModelID` of two models |

The last two were observed on `persistentModelID`; for `id` they follow from the equality in the first
row. The identifier is stable only up to the first save, which replaces it (`insert_lifecycle`,
`saved.id`), so an identifier read before that save is not to be compared with one read after it.

`testFirstAppMacrosExpandAndCompileOnTarget` can therefore check these three facts on models that are
in no context, in its run with the argument `identity`.

## Additional oracle questions from implementation review

- U4: `compile_configuration_identifiable` checks the `Identifiable` requirement
  and associated identifier type. `configuration_identifier` observes the
  actual identifier type, name equality and equality across configurations
  with equal arguments, a different name or different `allowsSave`.
- U11: `compile_relationship_optional_model` and
  `compile_relationship_set_model` independently check the two candidate
  collection conformances, so a compiler rejection of one cannot obscure the
  other. The existing array and optional-array case continues to compile-check
  those forms.
- U7b: `fetch_excluding_pending_identity` compares returned models with the
  retained originals by object and identifier, observes context membership and
  changed state, and reads the originals' values and pending state before and
  after fetching with pending changes excluded.
- U10: `read_only_container_error` isolates the initialization step and compares
  the thrown error to each documented SwiftDataError constant available on the
  oracle runtime.
- U3: `entity_stored_property_order` records the unsorted names of four stored
  properties whose declaration order differs from alphabetical order.
- U7: `descriptor_negative_limit` and `descriptor_negative_offset` each assign
  -1 and read it back without fetching. `fetch_negative_limit` and
  `fetch_negative_offset` each use three saved models and change one parameter
  to -1. The negative offset case uses a positive limit of two, isolating the
  negative offset from the count-request restriction observed earlier.

The oracle answered these questions as follows.

- `configuration_identifier` records `Foundation.URL` for the identifier type.
  The identifier is stable across reads and configurations with equal arguments,
  different names, and different allowsSave, even though configuration equality
  distinguishes the latter two. It does not equal the name. The compile probe
  confirms Identifiable conformance and the associated ID type.
- The compiler rejects a plain optional model unless its wrapped type is a
  Sequence of persistent models, and rejects Set<Model> as a
  RelationshipCollection. The repaired metatype checks confirm that an optional
  model and a bare Set<Model> do not conform, while optional arrays and
  optional sets of models do.
- `fetch_excluding_pending_identity` returns the original objects and identifiers
  in the same context. It restores saved values on the returned objects while
  retaining their changed flags and membership in changedModelsArray. The
  nonmatching original retains its pending change. The context remains changed.
- `read_only_container_error` reports `SwiftDataError.loadIssueModelContainer`.
- `entity_stored_property_order` records declaration order: zebra, apple, middle,
  banana.
- Both negative descriptor setters retain -1. `fetch_negative_limit` returns
  all three saved values in order, and `fetch_negative_offset` throws NSError.
  `fetch_negative_offset_error` isolates the same negative-offset fetch from
  container setup and saving. It records the thrown NSError domain
  NSSQLiteErrorDomain and code 20 for a fetch of three saved rows with limit 2
  and offset -1.

## Review follow-up observations

- U9: `relationship_initializer_many` records no inverse links before
  insertion when the to-many property is assigned through an initializer.
  Insertion establishes both links and attaches the graph. In contrast,
  `relationship_initializer_one` records the inverse immediately when the
  child's initializer assigns its to-one parent. The backing storage
  distinguishes initial relationship values from later setter calls,
  completing the deferred links on insertion.
- U8: `unique_replace_related` records the existing parent surviving with
  both the old and incoming members, not replacement of the array. Both
  children point to the survivor, including from a second context. The
  incoming parent retains its own held member array.
  `unique_two_attribute_collision` records that the second existing row
  survives, retaining its two unique values with the incoming label.
  The implementation stages final changed snapshots before checking
  collisions, preventing an old unique value of a simultaneously modified row
  from causing a collision.
- U13: `context_disjoint_changes` records that the last save writes its
  stale snapshot, overwriting the first context's change to a different
  property. Both held objects retain their respective values. This
  contradicts the proposed field-wise merge. `context_update_deleted`
  records successful saving without resurrecting the deleted record. The
  stale instance remains attached, with isDeleted and context.hasChanges false.
- U5: `schema_missing_model_setup` records that the excluded type is absent
  from the schema, and its instance is detached. `schema_missing_model_insert`
  and `schema_missing_model_save` record that inserting a model absent from
  the container schema does nothing, and save succeeds without pending work.
  `schema_included_model_save` confirms that the same type is saved when included.
- U14: `identifier_order` records lexical comparison of factory-created
  identifiers for numeric primary keys 2 and 10, and lexical ordering of
  the entity and store names in the observed comparisons. Recreating the
  same factory identifier compares equal. `identifier_saved_order` records
  that two separately saved rows compare in save order and the same saved
  record fetched from a second context compares equal. The implementation
  assigns a monotonically increasing per-container order at save.
- U3: `entity_attribute_defaults` records literal integer and string
  defaults, nil for an optional without an initializer and an
  initializer-assigned attribute, empty originalName when unspecified,
  and the explicitly supplied renamed attribute's originalName. The
  model expansion passes the declared default expression into metadata.
- U7b: `fetch_excluding_pending_deletion` records that the deleted model
  is returned with its existing identity and deleted flag when pending
  changes are excluded. It remains listed for deletion, and saving removes
  it from the store.

The remaining unprobed variants include simultaneous edits whose final
unique values do not collide but whose old values do, different unique
property names and more than two colliding records, the ordering of a
factory identifier compared with a saved identifier for the same entity,
and the exact values and interoperability of identifier coding fields.

### Ended the process

`configuration_missing_model_save` called `ModelContext.save()` with autosave
disabled and one pending insertion of a model present in the container's
schema but absent from the only configuration's schema. The oracle terminated
the process, reporting that it could not identify a store capable of holding
that model. Saving an inserted model requires a configuration whose schema
includes its type. The crash case was discarded. The existing setup and
insert-only cases have goldens establishing that the container is created and
insertion attaches the instance and marks the context changed. The new
`configuration_matching_model_save` adds a configuration covering the inserted
model and observes saving at this neighboring input.

The oracle quarantined `identifier_coding_saved` because its three observations
differed. It was discarded. Two replacement cases independently observe selected
structural properties of saved identifier coding and the identity and ordering
after a round trip, avoiding a record of the complete encoded shape or context
registration. The replacement cases establish the saved implementation
object, matching entity and store fields, existence of primaryKey and a
string URI, and
equality and ordering after a round trip.

The additional review cases have oracle goldens:

- `identifier_temporary_order` records a strict, repeatable comparison between
  distinct temporary identifiers, and the temporary identifier precedes its
  saved successor. `identifier_order_twelve_saves` orders the rows by save
  order, including rows ten through twelve. `identifier_coding_temporary`
  and `identifier_coding_factory` round-trip equal identifiers. Both encode
  an implementation object with entityName, isTemporary, primaryKey and
  uriRepresentation fields. The factory case additionally records
  storeIdentifier and typedPrimaryKey fields, and its integer and string
  keys for 12 compare equal. The implementation preserves that coding
  structure and round-trip identity using the logical primary key and its
  typed Codable value. `identifier_factory_uri_components` establishes the
  factory URI: scheme developer-provided, the supplied store as host, and
  entity name and primary key as path components, without a port, query,
  fragment or user information, for the fixed inputs store, Row and 12.
  Generated saved and temporary identifier URI spelling was not observed;
  generated tokens use a UUID URN for the implementation's round trip. Temporary identifiers have a strict lexical ordering by their
  token, with temporary identifiers before saved ones. Saved ordering is
  numerical within an entity and store.
- `entity_expression_defaults` records the function result 19, optional
  integer 23, nil for the absent optional and both collection defaults,
  including an empty array. `entity_relationship_original_names` records
  the implicit originalName of the child relationship as its property name
  and the explicit originalName of the parent relationship as oldChildren.
- All three reversed uniqueness cases record the second original record as
  survivor with its existing unique values and the incoming label. The
  observed collision with the name attribute takes precedence over code
  independently of declaration and insertion order. The implementation
  resolves conflicts in unique attribute name order; different names and
  three or more constraints were not observed.
- `relationship_initializer_one_early` records the child's parent immediately
  but the parent's array is empty until insertion. In
  `relationship_initializer_many_mutation`, the appended child has an inverse
  before insertion while the remaining initially supplied child gains its
  inverse at insertion. The removed child stays detached. Pending initial
  references are tracked individually across mutations.
- In the two context relationship cases both children remain related after
  either save order. When the relationship change saves last, the stored
  name reverts to the stale original. When the attribute change saves last,
  the updated name remains and the relationship change persists. Committing
  an unchanged relationship therefore retains the current stored membership,
  refreshing the saving instance, and a model marked changed saves its held
  attribute snapshot. The later sequential required-child case distinguishes
  an inverse-only update, which refreshes the held attributes as well.

The exact generated saved and temporary URI contents remain unprobed.
The factory representation is now established for the fixed input by
`identifier_factory_uri_components`; URI escaping for keys or entity names
that contain URI delimiters is not recorded. The implementation percent-encodes
each path component independently.

## Further lifecycle and pending relationship review

- U6/U10: `reinsert_saved_deletion` records that reinserting an instance
  after a committed deletion attaches it, retains its permanent identifier,
  marks it changed and lists it as inserted. Save clears those flags but
  produces no stored row. This differs from ordinary insertion [Xi].
  `reinsert_pending_deletion` records simultaneous membership in inserted
  and deleted arrays. Save detaches the object, clears both flags and retains
  its stored record and identifier. Explicit insertion state is therefore
  distinct from whether an identifier is temporary.
- U8: `unique_incoming_change` records an incoming instance remaining
  attached after replacement, with no pending flags. Mutating it makes it
  a changed model and saving clears its flags without updating the surviving
  stored row. `unique_incoming_delete` records a pending deletion of that
  instance, followed by detachment without deleting the survivor.
  `unique_optional_nil` records two separately saved nil unique attributes
  as distinct rows, rather than treating nil as a colliding key.
  `unique_replacement_nil_attribute` and `unique_replacement_nil_to_one`
  record nil replacing a previously non-nil value; the latter also records
  the inverse being cleared.
- U9: `relationship_optional_many_nil` records both nil and empty optional
  to-many inputs as non-nil empty collections, from initialization through
  save and refetch in both contexts. The backing normalizes nil to empty.
- U7b: `predicate_to_one_excluding_pending` and
  `predicate_to_many_excluding_pending` record that relationship predicates
  match the related saved values with either setting of includePendingChanges.
  The returned roots and their related objects retain their context identity
  and current unsaved related values. Both related changes remain pending
  after the fetch. The implementation captures relationship identifiers
  with each stored record and evaluates predicates against a detached graph
  of saved snapshots, avoiding reads of another context's live related
  objects. Root values with pending changes included remain available to
  the predicate, as observed by `fetch_pending`.

The effects of reinsertion after editing other properties and changes to an
incoming replacement's unique key remain unprobed.

## Pending membership and sorting review

- U7: `sort_related_pending` and `sort_optional_related_pending` record
  that a sort following a required or optional to-one relationship uses
  the current related values when includePendingChanges is true. Excluding
  pending changes restores the order based on saved related values, while
  both returned models and their related objects retain identity and their
  current unsaved attribute values. This differs from relationship predicate
  matching, which uses recorded related attributes under both settings.
- U7b: `predicate_many_pending_membership` and
  `predicate_one_pending_membership` record that a root's pending relationship
  membership changes take part in matching when includePendingChanges is
  true. Excluding pending changes matches the saved membership and restores
  it on the returned root only. Both the original pending changes and inverse
  values on the related objects remain as they were before the fetch, even
  where the restored root and pending inverse disagree.
- U6: `reinsert_saved_deletion_fetch` records that an explicitly reinserted
  model is returned with its original object and identifier when pending
  changes are included, and counts as one match. With pending changes
  excluded, the fetch and count are empty. Neither fetch changes the
  attachment, insertion or pending flags. The next save leaves no stored row,
  as in `reinsert_saved_deletion`.

## Deletion review observations

- U9/U10: `delete_saved_required_child` records a required-parent child
  remaining in the held parent's array while deletion is pending. Save
  removes it only from the inverse array, clears the deletion and attachment
  flags, and leaves the other child in the stored membership. The
  implementation can remove an inverse even when the outgoing relationship
  is required and its value cannot be cleared.
- U10: `delete_unsaved_model` records that deleting a newly inserted model
  keeps it attached and listed as both inserted and deleted until save.
  Save detaches it without creating a record. `delete_unsaved_optional_child`
  and `delete_unsaved_required_child` observe the same lifecycle with a saved
  parent and existing child. The parent's held array loses the unsaved
  child only after save, and the detached child retains its own parent
  reference. The optional-parent case records both the new child and parent
  in changedModelsArray before and after marking deletion. The required-parent
  case records neither in changedModelsArray, even though the parent temporarily
  includes the new child. Deferred required inverse links therefore update
  membership without publishing a changed flag, and still participate in saving.
- U9/U10: `delete_required_parent_save` records that saving the deletion of
  a parent still referenced by a surviving child through a required property
  throws SwiftDataError, NSError domain SwiftData.SwiftDataError and code 1.
  The pending deletion remains, and both stored counts remain one. The other
  two required-parent deletion probes also catch that save error. The
  implementation checks saved and pending required references before altering
  the store. `delete_required_parent_error_constant` confirms the error equals
  SwiftDataError.modelValidationFailure, and no other tested constant.

The implementation resolves committed relationship references before
removing any records in a save, and unlinks both pending and committed
relationships of a deleted row. The following oracle observations confirm
these paths:

- U9/U10: `delete_required_endpoints_child_first` and
  `delete_required_endpoints_parent_first` mark both models deleted without
  changing the held parent's membership until save. Save succeeds in either
  call order, removes both records, detaches both instances, clears their
  change and deletion flags and empties the held parent's array.
- U9/U10: `delete_child_after_reparent` moves a saved child to another
  parent before marking it deleted. All three models are listed as changed;
  the child remains listed as changed and deleted until save. Save detaches
  it, clears both parents' held references to it, retains the second parent's
  other child, and leaves the stored membership consistent with those values.
- U8: `unique_replacement_required_parent` inserts a replacement child with
  the same unique key and a different required parent. The original child
  survives with its original identifier and the incoming label and parent.
  Its first parent's array becomes empty, its second parent's array contains
  only the surviving child, and both held children reference the second parent
  while remaining attached. A second context reads the same stored membership.

The detached values of a saved child after deletion remain unprobed.

## Inverse inference and shared relationships

The following additional U9 public probes establish inverse inference and
shared relationship behavior:

- `relationship_explicit_and_secondary`: the explicitly paired children and
  parent properties name each other as inverses. The secondary optional
  relationship has no inverse. Assigning it to another parent's child and
  clearing it leaves both parent arrays and both children's parent references
  intact before insertion, after save and in a fresh context.
- `relationship_self_reference_implicit`: a sole optional self-reference
  is its own inferred inverse. Assigning the first node's next to the second
  links both directions; assigning the second's next to the third breaks the
  initial pair and links the second and third. Inserting and saving only the
  first node leaves the other two detached, and the sole stored row has no
  next reference. This confirms the reciprocal behavior of a self-reference.
- `relationship_self_tree`: explicitly paired parent and children
  relationships on one type name each other as inverses. Inserting the root
  attaches its descendants; saving and fetching preserve both sides. Moving
  a leaf to another branch updates both arrays and the leaf's parent.
- `relationship_many_to_many_remove` and `relationship_many_to_many_delete`:
  explicitly paired to-many relationships preserve shared memberships from
  either assignment direction, on insertion, save and fresh-context fetch.
  Removing one membership removes only the matching inverse link. Deleting
  a shared member and saving clears its links from both remaining groups
  and detaches the member.
- `relationship_unpaired_optional_inference`: two undecorated optional
  relationships from one model to another and one optional relationship back
  have no inferred inverse in either direction, both before and after
  container construction. Assigning or clearing any of these relationships
  leaves the other two unchanged, both detached and attached. Assigning both
  forward references and saving preserves both assignments with a nil back
  reference on a fresh-context fetch.

The in-memory implementation indexes records and held instances by stable
identifier token, retaining their ordered collections for iteration. A
materialization traversal refreshes each clean registered model at most
once per fetch, save, rollback or lookup, including cyclic and shared graphs.

## Required membership removal and unpaired target deletion

- U9: `remove_required_child_save` removes a saved child from a parent's
  to-many array while the child's to-one property is required. It records
  membership, attachment, deletion and change flags before and after removal
  and save, whether save throws (type, domain, code and validation comparison),
  and the stored parent's membership and child count. The potentially
  process-ending reads of the removed child's required reference are isolated
  in `remove_required_child_pending_reference` before saving and
  `remove_required_child_saved_reference` afterward. A fresh-context child
  fetch and the subsequent reference read are likewise separate in
  `remove_required_child_stored_fetch` and `remove_required_child_stored_reference`.
- U9/U10: `delete_unpaired_optional_target` deletes the target of an optional
  relationship with no opposite property, observing its schema inverse name,
  held reference before and after deletion and save, save outcome, the fresh
  context's reference, and its value after a refetch in the original context.
  `delete_unpaired_required_target_save` repeats the deletion with a required
  reference, recording the outcome including an NSError domain and code and
  comparison with the validation error constant, and the stored counts.
  `delete_unpaired_required_pending_reference` and
  `delete_unpaired_required_saved_reference` isolate the held-reference reads
  immediately after deletion and after saving. The fresh-context fetch and
  required reference read are likewise isolated in
  `delete_unpaired_required_stored_fetch` and
  `delete_unpaired_required_stored_reference`.


### Ended the process

With an owner and target saved and no inverse relationship on the target,
`delete_unpaired_optional_target` and `delete_unpaired_required_stored_reference`
ended the oracle process after deleting and saving the target. The diagnostic
reports that the target instance was invalidated because its backing record
could no longer be found in the store. The required-target case is bounded by
`delete_unpaired_required_stored_fetch`, which successfully fetches the owner
and reads its own code after the deletion. The terminating probes attempted
to read the target's code through the owner's relationship in a fresh context.
Reading a stored attribute of a related target requires its backing record
still to exist. The optional case also attempted a later refetch; its original
oracle run does not establish those later observations. The repaired probes
check reference presence and identifier equality one step short of reading the
missing target's stored attribute. The new `unpaired_optional_target_retained`
and `unpaired_required_target_retained` cases read the target's code at the
nearest valid input, leaving the saved target in the store.

The other oracle answers establish the following.

- `remove_required_child_save` removes the child from the held parent's array
  immediately and marks the parent and removed child changed. Save throws
  SwiftDataError.modelValidationFailure (domain SwiftData.SwiftDataError,
  code 1). The held membership and change flags remain pending, while the
  stored membership still contains both children. The pending and saved
  reference probes show that both held children still reference the parent,
  and the stored fetch and reference probes confirm the same committed links.
- `delete_unpaired_required_target_save` records a nil schema inverse name
  and a successful deletion save, leaving one stored owner and zero stored
  targets. The pending and saved reference probes record that the held owner
  still references the original target and can read its held code even after
  that target is detached. The fresh-context fetch reads the owner's code.
  This behavior differs from the validation error observed when a surviving
  required reference has an inverse.

- The repaired `delete_unpaired_optional_target` records successful save with
  the held owner still referencing the detached target. A fresh context
  retains a non-nil reference with the deleted target's identifier although
  the target fetch count is zero. Refetching in the original context replaces
  the held reference with a distinct instance of the same missing target.
- The repaired `delete_unpaired_required_stored_reference` confirms that the
  fresh-context reference has the original target identifier and belongs to
  the reading context. The retained-target probes confirm normal attribute
  reads while the target record still exists.

The implementation validates paired required relationships against the
projected saved and pending relationship graph before modifying the store.
Removing a required inverse marks the affected model changed while retaining
its held reference. A failed validation retains pending changes and the
previous store. For deleted targets without inverses, a referenced identifier
can be materialized as an attached invalidated model, whose attribute read
terminates the process.

The one-to-one probes extend U9 to saved owners with optional partners
and an explicit required inverse on the partner.

- `relationship_required_one_to_one_replace`: moving a second owner's
  partner to the first owner clears the second owner's optional reference.
  The displaced partner retains its required reference to the first owner.
  All four models are changed. Save throws modelValidationFailure and
  preserves the pending values and flags; a fresh context reads the original
  two pairs and their original identifiers.
- `relationship_required_one_to_one_reassign_inverse`: assigning the
  displaced partner's required reference to the second owner before save
  temporarily clears the first owner's optional reference while the incoming
  partner still references it. The second owner and displaced partner are
  paired, and all four models remain changed. Save succeeds, restores the
  first owner's optional reference to its incoming partner, clears change
  flags, and persists the two swapped pairs with their original identifiers.

The implementation defers restoration of the optional slot cleared by the
required partner reassignment until save, and validates the projected graph
with that restoration before modifying stored values.

`relationship_required_one_to_one_reassign_optional` records the alternate
reassignment via the optional relationship. The oracle quarantined the
probe because three runs disagreed, so its results do not establish behavior.

## Reconciliation of competing saves

What the probes of the three following sections record, taken together. No save refreshes the
other context's held view.

1. A model the saving context marks changed stores the attributes that context holds, stale or not.
2. A to-many membership it changed is stored as it holds it. A member another context added is
   unlinked (its parent becomes nil); one another context moved or removed comes back; a deleted
   record does not come back.
3. Where a member's reference back is required, rule 2 cannot unlink it: the save throws
   NSCocoaErrorDomain 1570.
4. A to-one reference it changed, whose inverse is to-many, decides: the model is listed by that
   parent alone, or by none, also when the other context moved it to a parent the saving context
   never changed.
5. Removing a required reference is rejected with `SwiftDataError.modelValidationFailure` before
   any of the stored state is compared.
6. A parent whose membership only gains a child through the child's required initializer is not
   marked changed: the addition joins the stored membership.

## Cross-context membership changes

The following U13 probes observe concurrent membership saves. These results
establish snapshot replacement with inverse reconciliation for the tested
cases.

- `context_concurrent_append_optional`: both contexts append different
  children to the same saved parent before either saves. Both saves succeed
  and each context keeps its held membership. A fresh context reads the
  second context's membership; the first appended child's record remains,
  with a nil parent.
- `context_concurrent_append_required`: with the child's parent required,
  the second save instead throws NSError in NSCocoaErrorDomain with code
  1570. Its pending changes remain, and the store retains the first save's
  membership and child records.
- `context_stale_append_after_move`: the first context moves a saved child
  to another parent and saves. The second context appends to the original
  parent's stale array and saves. Both held arrays retain their respective
  memberships. In a fresh context the moved child is back with its original
  parent, and no longer belongs to the other parent.
- `context_stale_append_after_removal`: when the first context removes
  a membership but keeps the child record, the second context's stale
  membership reinstates the child and its inverse, as well as appending
  the new child.
- `context_stale_append_after_deletion`: when the first context deletes
  the child record, the second save succeeds and removes the missing child
  from its held array. The stored array contains only the retained and
  appended children, and the deleted row does not reappear.

The saving context records the original membership when it first modifies
an attached to-many relationship. The validation projection compares it
with the latest stored membership, reconciles inverse records for the
changed snapshot, and rejects an omitted concurrent required reference
before modifying the store. The same reconciliation is committed after
staging, preserving the held arrays except for removed deleted records.

## Required inverse validation during concurrent membership changes

The following U13 probes establish the precedence of local required
relationship validation over a conflicting committed snapshot.

- `context_required_remove_after_append`: the local context removes a
  saved child from a parent's array while the other context appends a
  different child. The append saves successfully. The removal save throws
  SwiftDataError.modelValidationFailure. A concurrent append alone
  records the Cocoa error. The local parent and removed
  child remain changed, and the store retains all three child records
  with their required parent intact.
- `context_required_remove_before_append`: the same local removal fails
  before the other context saves, and retrying it after the successful
  append fails with the same SwiftDataError constant. Pending flags and
  committed membership remain consistent with the preceding case.
- `context_required_remove_after_remote_move`: when the other context
  moves the locally removed child to a different parent and saves, the
  local removal still fails with modelValidationFailure. The held local
  edits and change flags remain pending, and the store retains the remote
  move and required references.
- `context_required_remove_after_remote_delete`: the local removal also
  fails with modelValidationFailure after the other context deletes that
  child and saves. Pending local flags remain unchanged, and the deleted
  child does not reappear in the store.

A local attempt to remove a required inverse records an unresolved change
on the child. Save checks those changes before reconciling committed
membership snapshots, including when the target record no longer exists.
Reassigning or restoring the required relationship in the local context
resolves that change; pending one-to-one inverse restorations are also
considered before validation. Failed saves retain the unresolved changes.

## Cross-context insertions through the to-one side

These U13 probes distinguish the inverse updates produced by a required
initializer from ordinary assignment to an optional to-one relationship.

- `context_concurrent_to_one_required`: initializing each child with its
  required parent leaves the held parent arrays untouched until insertion.
  Insertion adds the child to its local parent array without marking the
  parent changed or listing it in changedModelsArray. Both saves succeed,
  and after the second save its held array includes both inserted children.
  The first context retains its own held membership. The store contains
  all three child records and all three required parent links.
- `context_concurrent_to_one_optional`: assigning each new child's optional
  parent attaches it immediately, adds it to the parent's held array, and
  marks the parent changed. Both saves succeed. The held arrays keep their
  individual snapshots; the stored membership is the second snapshot, and
  the first appended child's stored parent becomes nil.
- `context_stale_to_one_after_move`: declaring a new child's optional
  parent in a stale context after a remote move reproduces the snapshot
  replacement behavior of explicit membership assignment. Both contexts
  keep their held arrays, and a fresh context observes the moved child
  restored to its original parent along with the new child.

An inverse membership addition deferred by a required child initializer
is tracked independently of the parent's changed flag. On a concurrent
save the implementation combines that addition with the committed membership
and refreshes the saving context's held array. An ordinary relationship
assignment marks the parent changed and uses the snapshot replacement path.

The one-writer-at-a-time case `context_sequential_required_child_parent_name`
asks whether that deferred inverse addition also writes a stale attribute
snapshot. The first context saves and holds a parent, the second context
fetches it, changes its name and saves, then the first context inserts a child
through a required initializer without refetching the parent. It records the
held name, change flags and membership before insertion, before save and after
save, the save outcome, and the stored name, membership, parent identifier
and child inverse in a fresh context. There are no competing pending edits.
The `context_sequential_required_child_parent_name` golden records that the
held name remains original before save, the parent has no changes and is not
listed among changed models. The save succeeds, refreshes the held name to
the second context's updated value, and retains the inserted child and its
parent identity. A fresh context observes the updated name and the new
membership, including the child's required inverse. An inverse-only update
therefore retains the saved attributes and refreshes the held parent, while
a model marked changed saves its held attribute snapshot.

Three more strictly sequential U13 cases ask about interactions with the
same deferred inverse mechanism:

- `context_sequential_required_child_parent_fetch` reads the parent by an
  unrestricted fetch and then a name predicate after inserting the child but
  before saving. It records fetched names and identity and the held name,
  membership and change flags at each point.
- `context_sequential_required_child_insert_delete` begins with an existing
  saved child. After the other context has changed and saved the name, the
  first context inserts a new required child and deletes the existing child
  before saving, then records the save outcome and held and stored names and
  memberships.
- `unique_sequential_required_parent_membership` saves two parents and a unique
  child in the first context; the second context saves a different child at
  the initially empty parent. The first context then inserts a duplicate of
  the initial child whose required parent is the second parent. It records
  save outcome, held memberships, and the stored membership and parent of
  each child, including identifier preservation of the initial child.

Their goldens record the following.

- `context_sequential_required_child_parent_fetch`: insertion adds the child
  to the held parent's array, with the parent neither changed nor listed and
  the old name still held. The unrestricted fetch returns the held parent
  object with the updated name, and its array is then empty: the refresh also
  replaces the membership by the stored one, so the deferred addition is no
  longer shown. The name predicate matches the updated name and returns the
  same object, again with an empty array. The child and the context still have
  changes after both fetches.
- `context_sequential_required_child_insert_delete`: the parent is neither
  changed nor listed at any point. Before the save its array holds both
  children, afterwards only the new one. The save succeeds, but the held name
  stays "original" and the store holds "original" too, so the other context's
  saved name is overwritten. The new child is the only stored child, and its
  parent has the original identifier.
- `unique_sequential_required_parent_membership`: insertion of the duplicate
  leaves the original child listed by the first parent and lists the duplicate
  under the second, with no parent changed. The save succeeds. Afterwards the
  first parent lists no child and the second lists the child of each context,
  in the saving context and in a fresh one. Both stored children refer to the
  second parent, and the replaced child keeps its identifier.

Together with `context_sequential_required_child_parent_name`: a parent whose
array only gains a child is saved with the stored attributes, while deletion of
one of its children in the same save writes the attributes the saving context
holds, though the parent's change flag is false. What distinguishes the two
beyond these inputs is not recorded.

## Cross-context competing to-one edits

`context_concurrent_move_optional` and `context_concurrent_move_required`
start with three saved parents and a saved child pointing to the first.
Both contexts fetch and hold all three parents and the child before editing.
The first context moves the child to the second parent and saves; without
refetching, the second context moves its held child to the third parent and
saves. `context_concurrent_move_then_clear` uses the optional reference and
instead clears it in the second context. All three probes observe both held
sets of parent arrays, the child's held reference values and object identity,
context and model change flags and membership in changedModelsArray after
assignments and saves. They record the second save's outcome, NSError domain
and code and comparison with modelValidationFailure, and fetch all stored
parents and their memberships and the child's parent and identifier in a
third context. The goldens record the following.

- In the two move probes the second save succeeds. The store holds the child
  once, with its original identifier, under the third parent; the first and
  second parents have no child. The required and the optional reference give
  the same answer.
- In `context_concurrent_move_then_clear` the second save succeeds too. The
  stored child remains, its parent is nil and no parent lists it.
- In all three the first context keeps its held view after the second save:
  the second parent lists the child and the child references that parent. The
  second context keeps its own edit. Every change flag is false afterwards.
- Before the second save, the second context lists as changed the child, its
  old parent and, in the moves, its new one. The second parent, which only
  the first context changed, is not listed there, although after the save its
  stored membership no longer holds the child.

For these inputs the to-one value of the later save therefore decides, and
every stored inverse follows it, including that of a parent the saving
context did not touch.

The implementation applies this to every changed to-one reference with a to-many inverse, also to
one assigned the value the context already held; that last case is not verified against the oracle.
A to-one inverse keeps no such rule.

## Unique collisions with required and unpaired references

The following U8 cases ask how a unique collision affects models that refer to
an object merged away. All changes are made in one context, with a fresh context
reading the committed state after the attempted save.

- The `unique_unpaired_optional_*` and `unique_unpaired_required_*` cases
  insert a new owner referring to an incoming target whose unique code matches
  a saved target. Separate cases record save outcome and stored rows, held
  reference identity, and stored reference identity. The schema's inverse name
  is recorded to establish that these references are unpaired.
- `unique_modify_required_children` and its reference cases change a saved
  parent's unique code to match another saved parent. The changed parent has a
  child with a required inverse. They observe save outcome, the surviving row
  identifiers, membership and the child's reference in both contexts.
- `unique_double_collision_required_children` and its reference cases insert a
  parent whose two unique attributes match two distinct saved parents. Both
  saved parents have required children, so either collision loser has a child.
  They observe the same outcomes and references as the preceding case.

Required references are read in separate cases from the save and row counts,
so a terminating access can be distinguished from save failure. Reference
observations compare identity without reading attributes of a possibly missing
backing record.

The six `unique_unpaired_optional_*` and `unique_unpaired_required_*` goldens
record a failed save, with NSCocoaErrorDomain code 1560 rather than
`SwiftDataError.modelValidationFailure`. The original target's row and label
remain, no owner is saved, and the held owner still refers to the incoming
target, with an identifier distinct from the original.

The three `unique_modify_required_children*` and three
`unique_double_collision_required_children*` goldens record a failed save with
NSCocoaErrorDomain code 134111. Both original parent rows and their labels
remain; the children retain their original parent identifiers and memberships
in the saving and fresh contexts. The original objects remain attached.

Thus uniqueness replacement must fail atomically if it would remove a row
still referenced by an unpaired relationship or a required inverse. The
implementation restores the pending state on failure to preserve the held
references and leave the committed store unchanged.

The following U8 probes address those two open cases:

- `unique_incoming_required_child` saves an original parent with no children,
  then inserts a duplicate parent and a new child whose required parent is
  the incoming model. It records the save outcome, surviving row identifiers,
  and stored membership. The held-reference and stored-reference variants
  compare the child's parent with the original and incoming identifiers and
  the respective context's objects.
- `unique_collision_mixed_references` saves two parents, each with a required
  child and an observer with an unpaired optional reference to the parent.
  It verifies the observer's schema inverse name, then changes the second
  parent's unique code to match the first. Either losing row therefore has
  both kinds of reference. It records the save error domain and code (if any),
  committed rows, identifiers, and membership. Separate variants observe
  the stored required and unpaired references by identifier.

All three `unique_incoming_required_child*` goldens record NSCocoaErrorDomain
134111. The original parent's identifier and label remain the only saved
parent, and no child is saved. The held child still refers to the incoming
parent by object and identifier, both remain attached, and membership is
unchanged. The collision must therefore be checked before transferring any
incoming relationships to the surviving parent.

All three `unique_collision_mixed_references*` goldens also record
NSCocoaErrorDomain 134111. The original codes, labels, parent identifiers,
children, memberships and observers remain saved, with each reference to its
original parent. A required inverse takes precedence over the unpaired
reference error when both refer to a collision loser.

## References made after a successful unique replacement

The `unique_saved_duplicate_*` cases extend U8 with a separate save for each
step. They save an original target, insert and save its unique duplicate, then
construct and insert a new owner referring to the retained duplicate instance.
Four model shapes distinguish a required and an optional to-one property,
each with and without an explicit to-many inverse. Each records the schema
inverse, the attachment and identifier equality after replacement, the outcome
of the later owner save (including error domain and code), and committed target
labels, identifiers and owner codes in a fresh context.

Separate held-reference and stored-reference cases compare the reference with
both target identifiers and the corresponding context's objects. For the
paired shapes, separate held and stored membership cases record counts and
owner identity. The save cases do not read the potentially invalid relationship.
The `unique_saved_duplicate_unpaired_required_*` goldens record a successful
replacement followed by a failed owner save with NSCocoaErrorDomain code 1570.
The duplicate stays attached with a distinct identifier; the held owner still
refers to it, no owner is stored, and the original identifier retains the
replacement label.

The `unique_saved_duplicate_unpaired_optional_*` and
`unique_saved_duplicate_paired_optional_*` goldens record a successful owner
save. The held and stored to-one references become nil, with the saved owner
row retained. The paired held-membership case records the incoming instance
still listing the owner while the original instance lists none. The fresh
reader sees no stored membership. Both target instances remain attached with
distinct identifiers.

The three `unique_saved_duplicate_paired_required_*` goldens record an outer
NSError catch with NSCocoaErrorDomain code 134111 before `replacementAttached`
is recorded. The initial save of a parent with the same empty to-many and
required inverse succeeds in `unique_incoming_required_child`. Together
these observations support rejecting the replacement even when the losing
target's to-many relationship is empty. The implementation validates the
relationship's schema when the target is merged away.

## Pending-owner fetches after a successful unique replacement

The `unique_duplicate_pending_*` cases extend U7 and U8. Each saves an
original target, then its duplicate, and inserts a new owner pointing to the
retained duplicate instance through an unpaired to-one property. They fetch
in the same context, with pending changes included by default:

- `unique_duplicate_pending_required_sorted` sorts owners by their own code
  before saving the owner.
- `unique_duplicate_pending_required_sorted_after_failure` first attempts the
  owner save, records its outcome and error domain and code, then performs the
  same sorted fetch.
- `unique_duplicate_pending_required_predicate` filters owners by their own
  code before saving.
- `unique_duplicate_pending_optional_nil_predicate` uses an optional reference
  and filters owners whose reference is nil before saving.

Each records whether the owner is pending, the fetched codes and whether
returned owners are the held instance. Separate reference variants record
whether the fetched and held references still designate the duplicate object
and identifier, and nil status for the optional case. The fetch-only cases
avoid reading the potentially invalid reference, so that the fetch outcome
can be isolated.

The sorted and own-code predicate goldens before save both return the pending
owner (code 10) with its reference to the duplicate intact. The optional
nil-predicate goldens return an empty result and the held owner still refers
to the duplicate; the reference is not nil before save. Comparison models
therefore resolve references to retained instances without committed rows
when pending changes are included.

### Ended the process

The original `unique_duplicate_pending_required_sorted_after_failure_reference`
case attempted `ModelContext.fetch` sorted by `Owner.code` in the saving
context, then accessed `Owner.target` and its identifier on the fetched and
held objects. The owner was pending after inserting a required reference to a
uniquely replaced duplicate with a distinct identifier and attempting a save
that failed. The oracle reported a missing relationship fault and terminated
with an unexpected-type error. The diagnostic does not isolate the precise
call within the fetch and reference reads. Reading a required relationship
requires a valid backing reference. The sorted fetch without reference reads
was independently quarantined because three runs differed, and was discarded;
no stable answer for that fetch follows from either result.

The repaired `unique_duplicate_pending_required_sorted_after_failure_reference`
records NSCocoaErrorDomain 1570, a pending and attached owner with code 10,
and a context with changes. It does not fetch after the error.
`unique_duplicate_pending_required_surviving_target` points the owner at the
surviving target. Save succeeds, pending status becomes false, and the sorted
fetch returns the held owner with its surviving reference intact.

`unique_duplicate_pending_required_after_rollback` records error 1570 and
pending status before rollback. After rollback the original owner is detached,
but the sorted fetch returns a different instance with code 10. The
implementation retains the failed insertion's snapshot locally in the saving
context for this fetch, without adding a row to the committed store.

The following additional cases ask about the persistence of that fetched
replacement instance and about other pending fetch paths:

- `unique_duplicate_pending_required_after_rollback_identity` records
  identifier equality with the pre-rollback owner, attachment, inserted status
  and context changes for the replacement instance. Its separate reference
  variant compares the required target's object and identifier with both
  original and incoming targets.
- The `refetch` and `save` variants of that case record visibility on a
  subsequent fetch, including object and identifier comparisons, and in a
  fresh context. The save variant attempts a further save and records its
  outcome and error domain and code before fetching again.
- `unique_duplicate_saved_owner_fetch` saves an owner with a required
  reference to the surviving target, then changes it to the already merged
  duplicate. It fetches by the owner's own code and records pending status,
  errors and return identity. The reference variant additionally compares
  the held and fetched reference with the duplicate.
- `unique_duplicate_pending_owner_traversal` inserts an owner referring to
  the duplicate and another model referring to that pending owner. A
  predicate traverses both relationships to compare the target's code. Its
  reference variant records both held and fetched owner and target identity.

The rollback identity golden records a different fetched owner identifier
from the pre-rollback owner. The fetched instance is attached to the context,
is absent from its inserted models, and the context has no changes. The
refetch golden records an empty fresh-context fetch and an empty second fetch
in the saving context. The save golden records a successful later save and
empty subsequent fetches in both contexts. The context-local failed insertion
snapshot consequently receives a new identifier and is removed from fetch
membership when it is returned; its registration permits lookup by that
identifier.

The saved-owner and predicate-traversal goldens return the held owners or
root models with the references intact. The saved-owner predicate matches code
10 and the traversal predicate matches the root with code 20. In both cases
the held reference has the duplicate's identifier.

### Ended the process

The original `unique_duplicate_pending_required_after_rollback_reference`
case attempted to read the required `Owner.target` relationship and its
identifier after the owner's failed save with error 1570, rollback, and a
sorted fetch returning a different owner instance. The oracle reported a
missing relationship fault and terminated with an unexpected-type error.
The successful identity case bounds the operation immediately before the
reference read. Reading the required target requires a valid backing
reference; the terminating diagnostic does not establish a target value.
The repaired probe stops before the relationship read. Its golden confirms
that the fetched owner is registered under its new identifier.

The original `unique_duplicate_saved_owner_after_rollback` case saved an
owner with a surviving target, changed its required reference to the merged
duplicate, attempted save and rolled back, fetched that owner, and read
`Owner.target` and its identifier. The oracle reported a missing relationship
fault, a failed validation recovery with NSCocoaErrorDomain code 1570 for the
required target, and terminated with an unexpected-type error. The diagnostic
raises the same backing-reference precondition as the preceding crash; it
does not establish the result of the fetch or the restored reference. The
repaired case stops before reading the relationship, recording fetch identity,
attachment and fresh-context visibility. Its golden records error 1570 before
rollback, the same saved owner and identifier after rollback, still attached
but absent from the pending array, and no context changes. A fresh context
also fetches an owner with code 10. The neighboring
`unique_duplicate_saved_owner_valid_rollback` case creates a second valid
saved target, changes the saved owner's reference to it, and rolls back
without attempting an invalid save, then reads the restored relationship.
The previously recorded `unique_duplicate_saved_owner_fetch_reference`
bounds the pending relationship before attempting the failing save. The
`unique_duplicate_saved_owner_valid_rollback` golden returns the held saved
owner, with its original target and identifier restored and no pending
changes. Together these observations narrow the missing backing-reference
precondition to the required relationship whose save failed because its
target had no stored row and which is accessed in the saving context after
rollback. The implementation marks that relationship unresolved on rollback,
without invalidating the owner's other properties or changing the committed
row; assigning a valid target replaces the faulted relationship.


## Model actor and context identifier lookups

The `actor_subscript_*` cases extend U12 with a saved identifier supplied by
another context. A model actor looks up a known identifier, a changed
identifier after the writer saves again (with and without an earlier held
reference in the actor), an identifier of a different model type, and an
identifier of a model deleted by the writer (with and without a held
reference). They record nil status, context attachment, identifier equality,
held-object identity, and the label when accessing it is part of the case.
For each deleted-identifier variant, value access has a separate probe from
lookup and attachment, so a terminating read does not obscure whether the
subscript returned a model. The actor's operations complete before the
writer's next edit and save.

`context_model_known_identifier` saves a model, calls `model(for:)` in a fresh
context, and compares its type, label, context and identifier. It records
`registeredModel(for:)` before and after lookup and identity with the model
returned by a fetch.

The `context_model_known_identifier` golden records no registered model before
the lookup. `model(for:)` then gives a model of the right type, attached to the
fresh context, with the identifier asked for and the stored label. Afterwards
`registeredModel(for:)` gives that same object, and so does a fetch.

The six surviving `actor_subscript_*` goldens record a known identifier
returning an attached model with the saved identifier and original label.
An identifier of the wrong type returns nil. After a writer changes and saves
the label, the actor reads the updated label, including when it already holds
the model. After a writer deletes and saves the model, the actor still receives
an attached model with the matching identifier. If the actor held it before
the deletion, the lookup returns the same object.

### Ended the process

The oracle terminated in `actor_subscript_deleted_held_value` and
`actor_subscript_deleted_unheld_value` when reading `row.label` on the `Row`
returned by the actor's subscript after another context deleted the row and
saved. Both a previously held row and a newly looked-up row terminated with
the diagnostic that the model was invalidated because its backing data could
no longer be found. Reading a persisted property requires backing data that
has not been removed from the store. Both probes were discarded. The existing
deleted-identifier lookup probes stop before the property read, and the changed
and known identifier probes cover the nearest saved inputs with backing data.
