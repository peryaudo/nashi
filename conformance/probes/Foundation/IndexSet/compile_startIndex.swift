// SPDX-License-Identifier: Apache-2.0
// Compile probe: startIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_startIndex(_ r: Recorder) {
    let f: (IndexSet) -> IndexSet.Index = { $0.startIndex }
    _ = f
    r.record("compiles", true)
}
