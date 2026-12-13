// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.init(arrayLiteral:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_init_arrayLiteral(_ r: Recorder) {
    let p = IndexPath(arrayLiteral: 1, 2)
    _ = p
    r.record("compiles", true)
}
