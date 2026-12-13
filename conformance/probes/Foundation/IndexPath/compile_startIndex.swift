// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.startIndex.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_startIndex(_ r: Recorder) {
    let f: (IndexPath) -> Int = { $0.startIndex }
    _ = f
    r.record("compiles", true)
}
