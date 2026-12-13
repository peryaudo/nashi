// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.+=(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_plus_assign(_ r: Recorder) {
    var p: IndexPath = [1]
    p += [2]
    r.record("compiles", true)
}
