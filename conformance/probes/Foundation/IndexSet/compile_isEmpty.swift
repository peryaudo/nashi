// SPDX-License-Identifier: Apache-2.0
// Compile probe: isEmpty.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_isEmpty(_ r: Recorder) {
    let f: (IndexSet) -> Bool = { $0.isEmpty }
    _ = f
    r.record("compiles", true)
}
