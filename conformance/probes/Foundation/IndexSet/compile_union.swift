// SPDX-License-Identifier: Apache-2.0
// Compile probe: union(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_union(_ r: Recorder) {
    let f: (IndexSet, IndexSet) -> IndexSet = { $0.union($1) }
    _ = f
    r.record("compiles", true)
}
