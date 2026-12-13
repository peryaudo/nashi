// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.uuidString.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_uuidString(_ r: Recorder) {
    let s: String = UUID().uuidString
    _ = s
    r.record("compiles", true)
}
