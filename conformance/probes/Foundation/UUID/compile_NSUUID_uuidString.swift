// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.uuidString.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_uuidString(_ r: Recorder) {
    let s: String = NSUUID().uuidString
    _ = s
    r.record("compiles", true)
}
