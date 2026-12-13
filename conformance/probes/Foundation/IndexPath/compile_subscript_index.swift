// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_subscript_index(_ r: Recorder) {
    var p: IndexPath = [1, 2]
    let v: Int = p[0]
    p[1] = v
    r.record("compiles", true)
}
