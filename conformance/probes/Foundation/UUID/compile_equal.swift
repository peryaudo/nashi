// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.==.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_equal(_ r: Recorder) {
    let b: Bool = UUID() == UUID()
    _ = b
    r.record("compiles", true)
}
