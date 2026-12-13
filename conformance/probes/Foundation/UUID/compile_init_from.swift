// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.init(from:).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_init_from(_ r: Recorder) {
    let v = try? JSONDecoder().decode([UUID].self, from: Data("[\"00000000-0000-0000-0000-000000000000\"]".utf8))
    _ = v
    r.record("compiles", true)
}
