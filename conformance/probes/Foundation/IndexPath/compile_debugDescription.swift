// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.debugDescription.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_debugDescription(_ r: Recorder) {
    let f: (IndexPath) -> String = { $0.debugDescription }
    _ = f
    r.record("compiles", true)
}
