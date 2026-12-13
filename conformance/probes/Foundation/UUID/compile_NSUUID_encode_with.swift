// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.encode(with:).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_encode_with(_ r: Recorder) {
    let c = NSKeyedArchiver(requiringSecureCoding: true)
    NSUUID().encode(with: c)
    c.finishEncoding()
    r.record("compiles", true)
}
