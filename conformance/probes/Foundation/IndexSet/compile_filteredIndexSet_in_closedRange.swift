// SPDX-License-Identifier: Apache-2.0
// Compile probe: filteredIndexSet(in:includeInteger:) taking ClosedRange; it rethrows.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_filteredIndexSet_in_closedRange(_ r: Recorder) {
    let f: (IndexSet, ClosedRange<IndexSet.Element>, (IndexSet.Element) throws -> Bool) throws -> IndexSet = { try $0.filteredIndexSet(in: $1, includeInteger: $2) }
    let g: (IndexSet, ClosedRange<IndexSet.Element>) -> IndexSet = { $0.filteredIndexSet(in: $1) { $0 > 0 } }
    _ = (f, g)
    r.record("compiles", true)
}
