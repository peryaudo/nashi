// SPDX-License-Identifier: Apache-2.0
// Compile probe: intersection(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_intersection(_ r: Recorder) {
    let f: (IndexSet, IndexSet) -> IndexSet = { $0.intersection($1) }
    _ = f
    r.record("compiles", true)
}
