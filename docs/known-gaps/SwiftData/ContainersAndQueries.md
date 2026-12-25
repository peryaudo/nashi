<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftData/ContainersAndQueries

[Memo](../../spec/SwiftData/ContainersAndQueries.md). The queries themselves are [Query](Query.md), the store [Store](Store.md).

- `isUndoEnabled: true` traps: the target has no undo manager.
- Not verified against the oracle: what is drawn while the change of an animated query moves. What the target animates is what
  `withAnimation` animates there ([Animations](../SwiftUI/Animations.md)).
- The sixteen macros with `sectionBy` date from iOS 27.0 and are not declared.
- Migration plans stay with [Store](Store.md).
- Not verified against the oracle: what the memo lists under "Not probed".
- Open, not verified against the oracle: the number of `body` evaluations after a save that deletes, with autosave off and the results
  read in `body`, when (a) the deleted model is of another type and the query's result is empty, (b) the same with a nonempty result, and
  (c) another context deletes one of several fetched rows, or the only fetched row. The recorded counts are those of a local delete of a
  fetched row (`SwiftData/Query/delete_visible`, `animation_query_delete`); `SwiftData/Query/remote_delete_membership` records only the
  results. Settling this needs new probes, and the probe set is closed.
- Review finding open, not verified against the oracle: `Sources/SwiftData/ContainerModifiers.swift`:96: Open, not verified against the oracle: the model context seen by the content of `View.modelContainer(for:)` whose container cannot be made, when an outer view or scene has already set a container.
- Review finding open, not verified against the oracle: `Sources/SwiftUI/ViewNode.swift`:536: Open, not verified against the oracle: whether a view with an animated `@Query` draws a change in the query's animation when the change leaves that query's results alone, for example an insert, save or property write of a model of another type in the same container.
