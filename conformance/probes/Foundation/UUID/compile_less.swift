// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.<, without an availability guard (K2).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_less(_ r: Recorder) {
    let b: Bool = UUID() < UUID()
    _ = b
    r.record("compiles", true)
}
