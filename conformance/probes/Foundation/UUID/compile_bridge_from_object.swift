// SPDX-License-Identifier: Apache-2.0
// Compile probe: the bridge from NSUUID to UUID.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_bridge_from_object(_ r: Recorder) {
    let u = NSUUID() as UUID
    _ = u
    r.record("compiles", true)
}
