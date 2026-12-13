// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.init?(uuidString:).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_init_uuidString(_ r: Recorder) {
    let v: UUID? = UUID(uuidString: "00000000-0000-0000-0000-000000000000")
    _ = v
    r.record("compiles", true)
}
