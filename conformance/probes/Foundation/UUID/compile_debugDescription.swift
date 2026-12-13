// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.debugDescription.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_debugDescription(_ r: Recorder) {
    let s: String = UUID().debugDescription
    _ = s
    r.record("compiles", true)
}
