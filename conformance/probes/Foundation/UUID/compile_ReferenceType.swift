// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.ReferenceType.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_ReferenceType(_ r: Recorder) {
    let t: UUID.ReferenceType.Type = NSUUID.self
    _ = t
    r.record("compiles", true)
}
