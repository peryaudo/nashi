<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/StoreOnDisk

The area covers a container whose configuration is not in memory only and that has no migration plan
([memo](../../spec/SwiftData/StoreOnDisk.md)). What it leaves out:

## Declared, and trapping

- **Migration plans:** a container given a migration plan. Automatic schema additions are described in the memo (D4).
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
- **File interoperability:** the SQLite layout is specific to Nashi. Interchange with Apple's stores is outside the scope.
- **Floating-point boundaries of optional attributes (open):** nil, negative zero, both infinities and NaN in
  `Float?` and `Double?` attributes, saved and fetched after reopening, with nilness, sign and classification.
  `floating_point_boundaries` records nonoptional `Double` only (memo, D8 and "Not probed"). It takes an oracle
  recording that the closed probe set gives no allowance for; no behavior is claimed to match.
- Opening the store under the default name, and an empty array of configurations (memo, "Not probed").
- Two processes that use one file at the same time, and competing edits of two contexts
  ([Store](Store.md#saves-of-two-contexts-with-competing-edits)).

## Undocumented

- The directory, file name and extension of the URL a configuration makes, and which names it refuses
  (memo, S1 and S11).
- The errors for a damaged file, another schema, a read-only store and a repeated name (memo, S9, S10, S12 and
  S13): the pages of the `SwiftDataError` constants give no description.

## Differences from public oracle goldens

- `duplicate_configuration_name`: the oracle records sameURL true, opened true, configurationCount 2 and
  files [true, true]. Nashi records sameURL true followed by duplicateConfiguration to avoid overwriting another schema.
- `reopen_identifiers`: the oracle records comparison results [false, true, true, false].
  Nashi records [true, true, true, true], retaining permanent identifiers across reopen (D6).
- `unique_reopen`: both record labels ["new"]; the oracle records original [false] and the target records
  original [true], retaining the saved row's identifier through the existing unique merge.

The public judge reports 39/42 passing.

## Other limits

- SQLite checks the database structure without page checksums. A changed byte inside an attribute payload
  can go undetected if the value still decodes.
- Required relationships that form cycles cannot be reconstructed from a file by the current model
  initializer, which requires initialized nonoptional relationship values (saving throws).
- Review finding open, not verified against the oracle: `Sources/SwiftData/DiskStore.swift`:75: Negative zero and NaN in a nonoptional `Float` attribute, saved and fetched by a new container: sign and classification after reopening. The target stores positive zero, as recorded for `Double`; no recording covers `Float`.
