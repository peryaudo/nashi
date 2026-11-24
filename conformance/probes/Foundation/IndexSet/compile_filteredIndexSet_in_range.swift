// SPDX-License-Identifier: Apache-2.0
// Compile probe: filteredIndexSet(in:includeInteger:) taking Range; it rethrows.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_filteredIndexSet_in_range(_ r: Recorder) {
    let f: (IndexSet, Range<IndexSet.Element>, (IndexSet.Element) throws -> Bool) throws -> IndexSet = { try $0.filteredIndexSet(in: $1, includeInteger: $2) }
    let g: (IndexSet, Range<IndexSet.Element>) -> IndexSet = { $0.filteredIndexSet(in: $1) { $0 > 0 } }
    _ = (f, g)
    r.record("compiles", true)
}
