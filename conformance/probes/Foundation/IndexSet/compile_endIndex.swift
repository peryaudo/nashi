// SPDX-License-Identifier: Apache-2.0
// Compile probe: endIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_endIndex(_ r: Recorder) {
    let f: (IndexSet) -> IndexSet.Index = { $0.endIndex }
    _ = f
    r.record("compiles", true)
}
