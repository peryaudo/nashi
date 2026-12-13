// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.index(before:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_index_before(_ r: Recorder) {
    let f: (IndexPath, Int) -> Int = { $0.index(before: $1) }
    _ = f
    r.record("compiles", true)
}
