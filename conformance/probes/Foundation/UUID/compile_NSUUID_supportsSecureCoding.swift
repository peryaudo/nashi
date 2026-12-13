// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.supportsSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_supportsSecureCoding(_ r: Recorder) {
    let b: Bool = NSUUID.supportsSecureCoding
    _ = b
    r.record("compiles", true)
}
