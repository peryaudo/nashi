<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftData/StoreOnDisk

The store of SwiftData in a file: a `ModelContainer` whose `ModelConfiguration` is not in memory only and
that has no migration plan. [SwiftData/Store](Store.md) specifies the schema, the context, fetching,
uniqueness, relationships and rollback; this memo adds what depends on the file. The public oracle observations are summarized below.

## Sources

Read 2026-12-20 from developer.apple.com (the JSON form of the reference pages, one page a second):

| Tag | Page |
|---|---|
| [MC] | https://developer.apple.com/documentation/swiftdata/modelconfiguration |
| [MCi] | https://developer.apple.com/documentation/swiftdata/modelconfiguration/init(_:schema:isstoredinmemoryonly:allowssave:groupcontainer:cloudkitdatabase:) |
| [MCu] | https://developer.apple.com/documentation/swiftdata/modelconfiguration/init(_:schema:url:allowssave:cloudkitdatabase:) |
| [MCb] | https://developer.apple.com/documentation/swiftdata/modelconfiguration/init(isstoredinmemoryonly:) |
| [url] | https://developer.apple.com/documentation/swiftdata/modelconfiguration/url |
| [mem] | https://developer.apple.com/documentation/swiftdata/modelconfiguration/isstoredinmemoryonly |
| [ro] | https://developer.apple.com/documentation/swiftdata/modelconfiguration/allowssave |
| [G] | https://developer.apple.com/documentation/swiftdata/modelconfiguration/groupcontainer-swift.struct (and its members `automatic` and `none`) |
| [CK] | https://developer.apple.com/documentation/swiftdata/modelconfiguration/cloudkitdatabase-swift.struct/automatic |
| [C] | https://developer.apple.com/documentation/swiftdata/modelcontainer |
| [Ci] | https://developer.apple.com/documentation/swiftdata/modelcontainer/init(for:migrationplan:configurations:)-1czix |
| [Cs] | https://developer.apple.com/documentation/swiftdata/modelcontainer/init(for:configurations:)-93ifi (no text beyond the signature) |
| [del] | https://developer.apple.com/documentation/swiftdata/modelcontainer/deletealldata() and https://developer.apple.com/documentation/swiftdata/modelcontainer/erase() (the latter has no text) |
| [Pre] | https://developer.apple.com/documentation/swiftdata/preserving-your-apps-model-data-across-launches |
| [Err] | https://developer.apple.com/documentation/swiftdata/swiftdataerror (the pages of `configurationFileNameContainsInvalidCharacters`, `configurationFileNameTooLong`, `duplicateConfiguration`, `loadIssueModelContainer`, `unknownSchema` and `backwardMigration` give names only) |
| [DS] | https://developer.apple.com/documentation/swiftdata/defaultstore |
| [AS] | https://developer.apple.com/documentation/foundation/url/applicationsupportdirectory |
| [W2] | https://developer.apple.com/videos/play/wwdc2023/10196/ (Dive deeper into SwiftData; transcript and code) |

## Scope and declarations

In scope, for a configuration that is not in memory: the six-argument initializer,
`init(isStoredInMemoryOnly:)`, `init(for:isStoredInMemoryOnly:)` and the initializer with a `url`;
`ModelConfiguration.url` and `id`; every `ModelContainer` initializer with a nil migration plan; and
everything `SwiftData/Store` implements, over such a container. One writer at a time, data of ordinary size.

The area adds no public symbol. Everything it uses is declared already and has its entry, with a compile
probe, under `SwiftData/Store` in `api-docs/SwiftData.json`, the area that owns `ModelConfiguration`,
`ModelContainer`, `ModelContext` and `SwiftDataError` and transcribes them whole. The area therefore has no
entries of its own. If an implementation or a probe comes to need a member that has no entry, the entry goes
to the area that owns its type; for a type that is not transcribed whole this is `SwiftData/<Type>`, which
the item does not add to `conformance/TARGET_AREAS.txt`.

Out of scope, and trapping: see [the gaps file](../../known-gaps/SwiftData/StoreOnDisk.md).

## Documented behavior

- A configuration is on disk unless it is told otherwise: `isStoredInMemoryOnly` is false by default in
  [MCi] and [MCb]. Storage in memory only is ephemeral [mem].
- `url` is where the storage lies on disk [url]. The app either gives the file's URL or lets the
  configuration make one from the app's entitlements, such as its group container [MCu] [W2]. No page gives
  the directory, the file name or the extension of a URL made that way (S1).
- Group container `automatic`, the default, roots the storage in the app's primary group container; `none`
  keeps it out of any group container [G]. What `automatic` gives an app without that entitlement is not
  said (S1).
- CloudKit `automatic`, the default, syncs through the primary container of the entitlements [CK]. [C] makes
  syncing depend on the entitlements including CloudKit.
- `allowsSave` false makes the storage read-only [ro]; [W2] gives template data as a use.
- The container carries out the reads of a fetch and the writes of a save on the storage, and keeps that
  storage consistent [C]. Model data saved this way is there in later launches of the app [Pre].
- With an empty array of configurations the container makes one from the entitlements and the default values
  [Ci], hence one on disk. The default name, recorded for configurations in memory, is "default"
  (golden of `SwiftData/Store/configuration_values`).
- Several configurations each describe part of the schema; [W2] gives two of them a file each, and one
  container covers both.
- When the app's schema has changed since the file was written, the container migrates the data by itself as
  far as it can, and takes a migration plan for the rest [C]. Which changes it can handle is not said there
  (S13).
- `deleteAllData()` removes the stored data at once and for good; `erase()` has no description [del].
- The default store is built on Core Data [DS]. That says nothing about the format of the file, and this
  memo specifies none.
- On iOS the application support directory is inside the app's sandbox [AS]. It is a candidate for the place
  of the file that S1 tests, not a documented answer.

## Required of the target by the item

These are Nashi's own requirements and not statements about Apple's software.

- **D1. Nashi uses SQLite** as decided in ADR-0350. The file identifies its format version and schema.
  Interchange with Apple's store files is outside the scope.
- **D2. Never from memory alone.** A configuration that is not in memory reads and writes its file. When the
  directory or the file cannot be created, read or written, the operation throws or traps. Directory
  components may be symbolic links. The store file itself must be a regular file.
- **D3. A save is whole per file.** A save stages each writable file in its own SQLite transaction. Interruption
  leaves each file at the old or new state. There is no transaction spanning configuration files.
- **D4. An empty file is an empty store** and is initialized when writable (`empty_file`). A structurally
  damaged file, unsupported format, or former Nashi JSON file is refused without rewriting it. A schema can add entities,
  including an entirely unrelated set, and optional or defaulted attributes. Existing entities outside the
  requested schema remain in the file. A changed attribute type and a new required attribute without a
  default cause opening to fail without rewriting the file.
- **D5. What identifies a schema** is its contents: entities, properties with their types, optionality,
  uniqueness and relationships. It does not depend on type order or hashes that vary between processes.
- **D6. Identity outlives the process.** The store's identifier and the models' permanent identifiers are kept
  in the file, and the identifier of a deleted model is not given out again after reopening.
- **D7. Two containers on one file** in one process must preserve each other's saves when they write in turn.
  The SQLite connection's change counter controls reloading. A writer that sees an intervening commit after
  its last read refuses the save, leaving the context's changes pending.
- **D8. Stored values** keep ordinary values, signed infinities, empty text and data, and nil. At the disk
  boundary, floating-point attributes normalize negative zero and NaN to positive zero
  (`value_kinds_reopen`, `floating_point_boundaries`).
- **D9. The place** comes from the same lookup as Foundation's directories, so that the file lies in the data
  container of `NASHI_DATA_CONTAINER` when it is set
  ([SandboxDirectories](../Foundation/SandboxDirectories.md#notes-for-the-target)). The container creates the
  directory of a URL that the configuration made, if it is missing. S11 decides this for a given URL.

## SQLite layout

The SQLite application ID identifies a Nashi store, and SQLite's user version identifies its layout.
`store_metadata` holds the store UUID and the last save order. `store_schema` maps entity names to their
property descriptions, including types, optionality, uniqueness and relationship metadata. Each
`entity_` table has the model UUID as its primary key, the permanent save order, a deletion flag for
tombstones still needed by relationships, and an `attribute_` BLOB column for each attribute. Entity and
attribute names in SQL identifiers use hex-encoded UTF-8. SwiftData uses Codable for individual attribute
values. There is no separate file envelope.

`store_links` stores an owner UUID, relationship name, position and target UUID for each link.
SQLite journals changes to entity rows, links and metadata together. A save compares incoming rows with
the last rows known to the connection and issues writes only for differences. Schema changes use the
same transaction mechanism. When adding an attribute, the column's SQLite default supplies the
encoded model default or nil to existing rows.

## Unspecified: confirm with a probe

Rules for all of these:

- A probe uses a store name of its own, unique to it, with file-private model types and autosave off.
- It removes the files of that name before it starts, since a run that ended early may have left some, and at
  its end, after it has let go of its containers. The files are those in the directory of
  `configuration.url` whose name begins with the URL's last component. It removes nothing else, and never the
  directory, unless the probe made it.
- It does not open a store under the default name: S1 reads `url` of such a configuration without a container.
- Paths are recorded relative to the home directory, or as booleans. Identifiers and store identifiers are
  recorded only as results of comparisons.
- Other files beside the store are part of Apple's format. Their names, number and sizes, and the size and
  contents of the store file, are not recorded.
- Errors are recorded as type and, for `SwiftDataError`, as the list of the constants that equal them (the
  method of `SwiftData/Store/read_only_container_error`); for an `NSError`, as domain and code.
- A case that may end the process is a probe by itself, beside a near one that does not.

The questions:

- **S1. The URL made by the configuration.** For the names nil, "", "stub", "two words", "dotted.name",
  "name.store" and "naïve", not in memory, record `name`, `url.isFileURL`, `url.hasDirectoryPath`, the last
  path component, and the parent directory relative to the home. Is the parent that of
  `URL.applicationSupportDirectory`, `Documents` or another? Is an extension added always, only when the
  name has none, or never? Does nil give the name "default" here also? Is the result the same with group
  container `.none` and `.automatic`, with and without a schema, and from each of the three initializers? Is
  `id == url`?
- **S2. The URL given.** For a URL in the temporary directory with the extension "data" and for one without an
  extension: is `url` the one given, unchanged? What is `name` when none is given: "default", or derived from
  the URL? `isStoredInMemoryOnly`, `allowsSave`.
- **S3. Equality.** Of two on-disk configurations: equal arguments; another name; the same name with two given
  URLs; the same given URL with two names; the same name on disk and in memory. Do equality and hash
  agree? This tells whether the URL takes part.
- **S4. When the file exists.** `fileExists` at `url` after the configuration is made, after the container is
  made, after an insert, and after the save. Does `container.configurations` hold the configuration with the
  same `url`? `fetchCount` in the new container: zero.
- **S5. Reading again.** Save three models, let go of the container and the context, make a new container of an
  equal schema and configuration: values in a sorted fetch; a fetch with a predicate, with a limit and offset,
  and `fetchCount`. `persistentModelID` equal to the one held from the first container; `storeIdentifier`
  equal; `registeredModel(for:)` with the old identifier before and after the fetch. The identifier
  encoded as JSON before and decoded after: does it equal the fetched one? A further insert and save, then
  a third container: four models with four different identifiers.
- **S6. What is not saved.** Over saved data: an insert, a property change and a delete, each left unsaved when
  the container goes away, then the state in a new one. The same after `rollback()`, and after
  `transaction(block:)` with a closure that throws. A saved change and a saved delete, as the contrast. A
  save that fails validation, then a new container: is the state that of the last good save?
- **S7. Relationships and uniqueness after reopening.** A parent with children and an inverse: membership as a
  set, the inverse of each child, and object identity between the two ways to reach it. A child moved, removed
  and nil; a deleted parent with the default rule; many-to-many; a relationship without an inverse. Then, in
  the new container: append a child and save, and read in a third. With a unique attribute: insert a model
  whose value is already in the file, save, and record the count, the surviving values and whether the
  identifier is the stored one; change a property into a collision.
- **S8. Two containers at once on one file,** one writer at a time. Both open; the first saves; does a new
  fetch in the second find it? Does a model the second held show the new value before and after a fetch? Then
  the second saves and the first fetches. Two containers in memory are separate
  (golden of `SwiftData/Store/container_isolation`), so the
  answer cannot be carried over.
- **S9. Read-only.** `allowsSave` false with no file: an error (which?), or an empty store, and is a file
  made? With a file saved before: does the container open, does a fetch read, what does `save()` after an
  insert throw, is the insert still pending, and is the file's data unchanged for a writable container
  afterwards? In memory the initializer throws `loadIssueModelContainer`
  (golden of `SwiftData/Store/read_only_container_error`).
- **S10. Several configurations.** Two names with a model type each: two files, and each type read back after
  reopening with both. One on disk and one in memory: what of each is there afterwards? Two configurations of
  one name, with different schemas: do they have one URL, and does the container accept them or throw, and is
  the error `duplicateConfiguration`? In memory two of one name are accepted
  (golden of `SwiftData/Store/container_duplicate_name`).
- **S11. Places and names that may be refused.** A given URL whose parent directory is missing: made, or an
  error? A URL that names a directory. A name with "/" in it, and one of 300 letters: what `url` is, and
  whether making the container throws `configurationFileNameContainsInvalidCharacters`,
  `configurationFileNameTooLong` or something else. A process may end at the configuration or at the
  container; each input is a probe of its own.
- **S12. A file that is not a store.** At the URL of the configuration the probe writes 4096 bytes of the
  letter "x", or a file of no bytes, before the container is made: an error (which constant, or which domain
  and code), or an empty store? Are the bytes of the first file still there afterwards?
- **S13. Another schema.** Save one model under a schema, then open the file with: (a) the same types in the
  other order; (b) the same types and another schema version; (c) one more model type; (d) only an unrelated
  type; (e) a type of the same entity name with one more optional property (two types of one name in two
  enclosing enums; record first that `Schema.entityName(for:)` agrees for them). For each: opened or an
  error, which, and the data found. By [C] some of these are migrated. (a) has to work on the target by D5.
  D4 describes the schema changes the target accepts.
- **S14. After removal.** Containers let go, the files removed as by the rule above, a new container of the same
  configuration: empty, and is the `storeIdentifier` after a save another than before?
- **S15. Value kinds.** The kinds of `SwiftData/Store` U15, saved and read in a new container: the same answer
  as from a second context of one container?
- **S16. Model actor.** An actor made from an on-disk container saves; does a new container read it?

Ended processes are recorded only as such, with the precondition and the probe pair that bounds it.

## Order of work for the probes

S1, S4, S5, S6 and S7 carry the first app and the item's goal. S8, S9, S10, S2, S3, S14, S15 and S16 follow.
S12, S13 and S11 come last: they tell which error the oracle gives, and the target must not stay silent
whatever they show. The set closes after the second review round of the item.

## For unit tests on the target, not for probes

- A later process reads what an earlier one saved, with identifiers and relationships, over one
  `NASHI_DATA_CONTAINER`; another data container starts empty. No oracle probe shows this, since a probe runs
  within one process: the gaps file names it as not verified against the oracle.
- The form of the first app: `ModelConfiguration(nil, schema: schema, isStoredInMemoryOnly: false)`, then
  `ModelContainer(for:configurations:)`; and an empty array of configurations, which uses the default name too.
- D2 with a store under a linked directory and a link at the store file's path.
- D3 with a directory that cannot be written and a process killed after each of 18 row writes, immediately
  before commit, and immediately after commit. D4 with a truncated database, a damaged b-tree page, a changed
  layout version, a legacy JSON store, a changed attribute type and a new required attribute without a default.
- One changed attribute in a 5,000-row store touches at most ten entity rows. Repeated fetches retain cached
  rows through the container's own save and until another connection commits.

## Not probed

- Opening a store under the default name on the oracle, and an empty array of configurations there. A probe that
  makes such a container, records the configuration's name and last path component, and removes the files at
  its end would settle both; the item gives every probe a name of its own instead.
- The moment of autosave of `mainContext` on an on-disk store. An insert with autosave on, then a second
  container's count after a fixed number of run loop turns, would show it; the timing may vary.
- Two processes that hold one file at the same time, and the data after a process is killed during a save.
- Floating-point boundaries for optional Float and Double attributes. Save nil, negative zero, both infinities,
  and NaN and record nilness, sign and classification after reopen. The target applies the same normalization
  as it does to a nonoptional scalar when a value is present.

## Public oracle coverage

The public sources in `conformance/probes/SwiftData/StoreOnDisk/` exercise the following questions.
The compile probe checks the first-app initializer expression without opening a default store. The
existing declarations and their owning compile probes remain in the Store and FirstAppInventory areas.

| Question | Public observations |
|---|---|
| S1–S3 | Generated names, home-relative directory and directory comparisons, explicit URLs, flags, identifier and equality |
| S4 | File existence before opening, at opening, after insert and save, configuration membership and empty count |
| S5 | Sorted and predicate-limited fetch, count, registered-model lookup, identifier coding/equality and additional saved model |
| S6 | Unsaved edits, rollback, successful edits, throwing transaction, failed validation and reopened contents |
| S7 | Reopened inverse membership, identity, additional child, moved and removed child, nullify deletion, unpaired and many-to-many relationships, duplicate and colliding unique attributes |
| S8 | Sequential writers with two containers, fetched and held values |
| S9–S10 | Read-only missing and populated stores, separate configurations, mixed storage and repeated configuration names |
| S11–S12 | Given URL with existing or missing parent, directory URL, slash and long names, damaged and empty files |
| S13 | Changed type order, schema version, added or removed entity and optional property added to the same entity name |
| S14–S16 | Removed store and new store identity, ordinary value kinds and floating-point classification, model actor save and reopen |

## Recorded answers

The following observations are from the named public goldens in `conformance/goldens/SwiftData/StoreOnDisk/`.

- S1 (`configuration_generated_urls`): nil is "default"; every name gets the suffix
  ".store", including an empty name and an already suffixed name. The parent is Library/Application Support
  under the home directory, with or without a schema or group setting. The URL is a file URL, not a directory,
  and equals the identifier.
- S2 (`configuration_explicit_urls`): the supplied URL is unchanged, the default name is "default", and
  the configuration is on disk and writable.
- S3 (`configuration_equality`): differing name, URL or storage mode causes inequality; equal arguments agree.
- S4 (`file_creation`): initialization of the configuration creates no file; opening the container
  creates the file and the count is zero. The configuration is present and the file exists before and after save.
- S5 (`reopen_fetch`): the sorted fetch returns 1, 2, 3, the filtered and limited fetch returns label
  "3", and the count is three.
- S6 (`unsaved_changes`, `rollback_reopen`, `saved_changes`, `throwing_transaction`,
  `failed_save_reopen`): unsaved and rolled back changes leave the original rows. Saved changes reopen
  as changed and pending labels; a throwing transaction preserves the before row. The validation case
  actually saves, leaves no pending changes, and reopens with one owner and zero targets.
- S7 (`relationship_roundtrip`, `relationship_move_reopen`, `relationship_delete_reopen`,
  `unpaired_relationship_reopen`, `many_to_many_reopen`, `unique_reopen`, `unique_collision_reopen`):
  inverse membership and object identity survive reopen; an added child persists, moving and removing
  children changes their parents, deleting a parent nullifies its child, unpaired and many-to-many
  membership survives. The unique replacement keeps the new label but compares unequal to the old
  identifier; collision leaves one row with the first label.
- S8 (`two_open_containers`): a second container reads the first's saved row; a held value remains old
  until the second fetch, then updates. The first subsequently reads the second's addition.
- S9 (`read_only_missing`, `read_only_existing`): a missing read-only file gives
  loadIssueModelContainer and creates nothing. An existing file opens, but save gives Cocoa error 513,
  leaves pending changes and preserves the saved contents.
- S10 (`two_configurations`, `duplicate_configuration_name`, `duplicate_configuration_same_schema`,
  `mixed_configurations`): distinct names and schemas yield separate files and saved rows. Repeated
  names with different schemas open, whereas the same schema and name gives duplicateConfiguration.
  The initial mixed-storage probe gave Cocoa error 513 during cleanup of the in-memory URL.
  The repaired `mixed_configurations` golden records different URLs and a disk file that exists after
  save. The saving context reads the disk-backed row "row" and the in-memory value 7. Reopening
  with both configurations reads the disk-backed row and an empty in-memory collection.
- S11 (`explicit_missing_parent`, `explicit_directory_url`, `invalid_slash_name`,
  `long_configuration_name`): missing parent directories are created. Existing directory URLs give
  loadIssueModelContainer; slash names and overlong names give their respective configuration errors.
- S12 (`damaged_file`, `empty_file`): damaged contents are preserved and opening gives
  loadIssueModelContainer. A zero-byte file opens empty and is changed.
- S13 (`schema_reordered`, `schema_added_entity`, `schema_added_property`, `schema_version`, `schema_unrelated`):
  reordering entities, adding an entity or optional property and changing only the version open and retain the recorded rows;
  the unrelated schema also opens and stores the unrelated entity.
- S5 (`reopen_identifiers`): registered lookup before fetch is false; the four comparison results
  are false, true, true, false; four distinct rows remain after another insertion.
- S14 (`remove_store_reopen`): removing the file gives an empty store and a different store identifier.
- S16 (`model_actor_reopen`): the actor saves without error and its label reopens.
- S15 (`value_kinds_reopen`, `floating_point_boundaries`): ordinary values compare equal,
  negative zero reopens as positive zero, infinities retain their signs, and NaN reopens as zero.


## Ended the process

The first oracle request for `duplicate_configuration_name` ended in a fatal error when
`ModelContext.insert(_:)` was asked to insert `Row(1, "row")` into a newly opened, empty on-disk
container with two configurations of the same name and URL, one describing `Row` and the other
`Other`. The diagnostic says a store that can hold the row could not be identified. In general,
an insertion requires a store in the container that accepts the inserted model's entity; the
observation does not show that configurations with duplicate URLs always fail at initialization.
The repaired probe stops after container creation and records its configurations and file existence.
`duplicate_configuration_same_schema` uses two equal configurations of the same schema and URL;
`two_configurations` uses distinct names and URLs and exercises the inserts and reopening.
