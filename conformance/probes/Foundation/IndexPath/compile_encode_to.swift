// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.encode(to:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_encode_to(_ r: Recorder) {
    let f: (IndexPath, Encoder) throws -> Void = { try $0.encode(to: $1) }
    _ = f
    r.record("compiles", true)
}
