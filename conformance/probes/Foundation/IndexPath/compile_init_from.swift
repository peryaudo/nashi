// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.init(from:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_init_from(_ r: Recorder) {
    let f: (Decoder) throws -> IndexPath = { try IndexPath(from: $0) }
    _ = f
    r.record("compiles", true)
}
