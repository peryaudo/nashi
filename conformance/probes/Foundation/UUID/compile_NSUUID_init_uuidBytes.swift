// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.init(uuidBytes:).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init_uuidBytes(_ r: Recorder) {
    var b = [UInt8](repeating: 0, count: 16)
    let o = NSUUID(uuidBytes: b)
    _ = o
    b[0] = 1
    r.record("compiles", true)
}
