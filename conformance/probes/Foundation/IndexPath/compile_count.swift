// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.count.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_count(_ r: Recorder) {
    let f: (IndexPath) -> Int = { $0.count }
    _ = f
    r.record("compiles", true)
}
