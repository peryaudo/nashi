// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.init().
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_init(_ r: Recorder) {
    let p = IndexPath()
    _ = p
    r.record("compiles", true)
}
