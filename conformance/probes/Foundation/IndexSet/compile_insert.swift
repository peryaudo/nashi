// SPDX-License-Identifier: Apache-2.0
// Compile probe: insert(_:) and the labels of its result.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_insert(_ r: Recorder) {
    let f: (inout IndexSet, IndexSet.Element) -> (inserted: Bool, memberAfterInsert: IndexSet.Element) = { $0.insert($1) }
    var s = IndexSet()
    s.insert(1)
    _ = f
    r.record("compiles", true)
}
