// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.append(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_append_array(_ r: Recorder) {
    var p: IndexPath = [1]
    p.append([2, 3])
    r.record("compiles", true)
}
