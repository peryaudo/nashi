// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.customMirror.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_customMirror(_ r: Recorder) {
    let f: (IndexPath) -> Mirror = { $0.customMirror }
    _ = f
    r.record("compiles", true)
}
