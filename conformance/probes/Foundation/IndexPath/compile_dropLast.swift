// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.dropLast().
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_dropLast(_ r: Recorder) {
    let f: (IndexPath) -> IndexPath = { $0.dropLast() }
    _ = f
    r.record("compiles", true)
}
