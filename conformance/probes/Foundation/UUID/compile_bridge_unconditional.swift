// SPDX-License-Identifier: Apache-2.0
// Compile probe: the forced bridge from NSUUID to UUID.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_bridge_unconditional(_ r: Recorder) {
    let o: NSUUID = NSUUID()
    let u = o as UUID
    _ = u
    r.record("compiles", true)
}
