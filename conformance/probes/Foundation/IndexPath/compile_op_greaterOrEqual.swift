// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.>=(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_op_greaterOrEqual(_ r: Recorder) {
    let f: (IndexPath, IndexPath) -> Bool = { $0 >= $1 }
    _ = f
    r.record("compiles", true)
}
