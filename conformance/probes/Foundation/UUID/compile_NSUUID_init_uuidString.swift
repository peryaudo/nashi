// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.init?(uuidString:).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init_uuidString(_ r: Recorder) {
    let o: NSUUID? = NSUUID(uuidString: "00000000-0000-0000-0000-000000000000")
    _ = o
    r.record("compiles", true)
}
