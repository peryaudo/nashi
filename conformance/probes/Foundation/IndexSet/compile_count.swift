// SPDX-License-Identifier: Apache-2.0
// Compile probe: count.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_count(_ r: Recorder) {
    let f: (IndexSet) -> Int = { $0.count }
    _ = f
    r.record("compiles", true)
}
