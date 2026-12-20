<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/StoreOnDisk

The area covers a container whose configuration is not in memory only and that has no migration plan
([memo](../../spec/SwiftData/StoreOnDisk.md)). What it leaves out:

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

- **A later process reads what an earlier one saved.** Probes run within one process. Unit tests on the
  target are to show it; no statement is made that it matches the oracle.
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
