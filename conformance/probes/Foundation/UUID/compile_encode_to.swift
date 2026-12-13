// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.encode(to:).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_encode_to(_ r: Recorder) {
    let d = try? JSONEncoder().encode([UUID()])
    _ = d
    r.record("compiles", true)
}
