// SPDX-License-Identifier: Apache-2.0
// Compile probe: makeIterator().
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_makeIterator(_ r: Recorder) {
    let f: (IndexSet) -> IndexingIterator<IndexSet> = { $0.makeIterator() }
    _ = f
    r.record("compiles", true)
}
