// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_subscript_range(_ r: Recorder) {
    var p: IndexPath = [1, 2]
    let s: IndexPath = p[0..<1]
    p[1..<2] = s
    r.record("compiles", true)
}
