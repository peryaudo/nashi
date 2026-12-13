// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID.init(uuid:).
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_init_uuid(_ r: Recorder) {
    let v = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0))
    _ = v
    r.record("compiles", true)
}
