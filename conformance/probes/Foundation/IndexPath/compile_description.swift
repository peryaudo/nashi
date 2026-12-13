// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.description.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_description(_ r: Recorder) {
    let f: (IndexPath) -> String = { $0.description }
    _ = f
    r.record("compiles", true)
}
