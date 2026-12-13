// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.append(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_append_indexPath(_ r: Recorder) {
    var p: IndexPath = [1]
    p.append(IndexPath(index: 2))
    r.record("compiles", true)
}
