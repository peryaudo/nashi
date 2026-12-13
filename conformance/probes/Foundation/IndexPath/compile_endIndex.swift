// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.endIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_endIndex(_ r: Recorder) {
    let f: (IndexPath) -> Int = { $0.endIndex }
    _ = f
    r.record("compiles", true)
}
