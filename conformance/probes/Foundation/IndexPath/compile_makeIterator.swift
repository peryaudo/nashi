// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.makeIterator().
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_makeIterator(_ r: Recorder) {
    let f: (IndexPath) -> IndexingIterator<IndexPath> = { $0.makeIterator() }
    _ = f
    r.record("compiles", true)
}
