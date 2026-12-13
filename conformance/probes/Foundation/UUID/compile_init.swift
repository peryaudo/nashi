// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.init().
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_init(_ r: Recorder) {
    let v = UUID()
    _ = v
    r.record("compiles", true)
}
