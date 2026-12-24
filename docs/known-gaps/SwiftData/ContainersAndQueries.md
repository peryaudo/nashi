<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/ContainersAndQueries

[Memo](../../spec/SwiftData/ContainersAndQueries.md). The queries themselves are [Query](Query.md), the store [Store](Store.md).

- `isUndoEnabled: true` traps: the target has no undo manager.
- `animation` and `transaction` of a query have no visible effect, as `withAnimation` has none.
- `Transaction` has no public initializer on the target (it belongs to SwiftUI), so `@Query(transaction:)` cannot be written with a
  value made by app code; `transaction: nil` in the other forms works.
- The sixteen macros with `sectionBy` date from iOS 27.0 and are not declared.
- The entries of this area have no compile probe yet.
- Migration plans stay with [Store](Store.md).
- Not verified against the oracle: what the memo lists under "Not probed".
