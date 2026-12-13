// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.getBytes(_:).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_getBytes(_ r: Recorder) {
    var b = [UInt8](repeating: 0, count: 16)
    NSUUID().getBytes(&b)
    r.record("compiles", true)
}
