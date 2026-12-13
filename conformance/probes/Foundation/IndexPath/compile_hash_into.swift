// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.hash(into:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_hash_into(_ r: Recorder) {
    let f: (IndexPath, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = f
    r.record("compiles", true)
}
