// SPDX-License-Identifier: Apache-2.0
// Compile probe: first.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_first(_ r: Recorder) {
    let f: (IndexSet) -> IndexSet.Element? = { $0.first }
    _ = f
    r.record("compiles", true)
}
