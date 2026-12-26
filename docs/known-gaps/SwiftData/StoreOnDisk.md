<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/StoreOnDisk

The area covers a container whose configuration is not in memory only and that has no migration plan
([memo](../../spec/SwiftData/StoreOnDisk.md)). What it leaves out:

## Not on SQLite

PROMPT.md §8 L6 asks for `SwiftData` on top of SQLite. A store is one JSON file of Nashi's own format instead,
read whole before a fetch and written whole at each save. Once the store is a database, a file written so will be
refused, not converted (ADR-0350).

## Declared, and trapping

- **Migration:** a container given a migration plan. A file written for another schema is to end in a thrown
  error or a trap; the automatic migration that the
  [documentation](https://developer.apple.com/documentation/swiftdata/modelcontainer) describes is not done.
- **History:** `ModelContext.fetchHistory(_:)`, `deleteHistory(_:)` and `author`.
- **Erasing:** `ModelContainer.erase()` and `deleteAllData()`.
- **CloudKit:** storage on disk with `CloudKitDatabase.private(_:)`. With `automatic` nothing is synced: an app
  on Nashi has no CloudKit entitlement.
- **Group containers:** storage on disk with `GroupContainer.identifier(_:)`. With `automatic` the app's own data
  container is used: an app on Nashi has no group entitlement.

The other gaps of [SwiftData/Store](Store.md) apply to a store on disk as well.

## Not verified against the oracle

- **A later process reads what an earlier one saved.** Probes run within one process. The cross-process unit test on the
  target passes; no statement is made that it matches the oracle.
- **The file's inner format** is Nashi's own. Apple's software is not claimed to read it, nor Nashi to read a
  file of Apple's.
- Opening the store under the default name, and an empty array of configurations (memo, "Not probed").
- Two processes that use one file at the same time, and competing edits of two contexts
  ([Store](Store.md#saves-of-two-contexts-with-competing-edits)).

## Undocumented

- The directory, file name and extension of the URL a configuration makes, and which names it refuses
  (memo, S1 and S11).
- The errors for a damaged file, another schema, a read-only store and a repeated name (memo, S9, S10, S12 and
  S13): the pages of the `SwiftDataError` constants give no description.

## Differences from public oracle goldens

- `empty_file`: the oracle records count 0 and unchanged false. Nashi records a
  loadIssueModelContainer error and unchanged true to preserve damage detection (D4).
- `schema_added_entity`: the oracle records others [] and rows ["saved"]. Nashi rejects the changed schema
  with loadIssueModelContainer (D4).
- `schema_added_property`: the oracle records the same entity name, codes [3] and notesNil [true].
  Nashi records the same entity name followed by loadIssueModelContainer (D4).
- `schema_unrelated`: the oracle records others [2]. Nashi rejects the changed schema with
  loadIssueModelContainer (D4).
- `duplicate_configuration_name`: the oracle records sameURL true, opened true, configurationCount 2 and
  files [true, true]. Nashi records sameURL true followed by duplicateConfiguration to avoid overwriting another schema.
- `reopen_identifiers`: the oracle records comparison results [false, true, true, false].
  Nashi records [true, true, true, true], retaining permanent identifiers across reopen (D6).
- `value_kinds_reopen`, `floating_point_boundaries`: the oracle normalizes negative zero and NaN.
  Nashi's disk format preserves these values (D8). The target records negativeZero true, and in the boundary probe code 3 is NaN and code 0 is negative.
- `unique_reopen`: both record labels ["new"]; the oracle records original [false] and the target records
  original [true], retaining the saved row's identifier through the existing unique merge.

The refreshed public judge reports 33/42 passing, including `mixed_configurations`.

## Other limits

- Required relationships that form cycles cannot be reconstructed from a file by the current model
  initializer, which requires initialized nonoptional relationship values (saving throws).
