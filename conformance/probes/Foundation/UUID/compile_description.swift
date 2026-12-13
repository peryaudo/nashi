// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.description.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_description(_ r: Recorder) {
    let s: String = UUID().description
    _ = s
    r.record("compiles", true)
}
