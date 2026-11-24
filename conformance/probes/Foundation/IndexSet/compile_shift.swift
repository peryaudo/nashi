// SPDX-License-Identifier: Apache-2.0
// Compile probe: shift(startingAt:by:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_shift(_ r: Recorder) {
    let f: (inout IndexSet, IndexSet.Element, Int) -> Void = { $0.shift(startingAt: $1, by: $2) }
    _ = f
    r.record("compiles", true)
}
