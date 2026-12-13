// SPDX-License-Identifier: Apache-2.0
// Compile probe: struct UUID.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_type_UUID(_ r: Recorder) {
    let c: UUID.Type = UUID.self
    r.record("compiles", c == UUID.self)
}
