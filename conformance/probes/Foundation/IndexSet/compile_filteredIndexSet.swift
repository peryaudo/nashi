// SPDX-License-Identifier: Apache-2.0
// Compile probe: filteredIndexSet(includeInteger:); it rethrows.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_filteredIndexSet(_ r: Recorder) {
    let f: (IndexSet, (IndexSet.Element) throws -> Bool) throws -> IndexSet = { try $0.filteredIndexSet(includeInteger: $1) }
    let g: (IndexSet) -> IndexSet = { $0.filteredIndexSet { $0 > 0 } }
    _ = (f, g)
    r.record("compiles", true)
}
