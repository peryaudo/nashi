// SPDX-License-Identifier: Apache-2.0
// Compile probe: the conditional bridge from Any to UUID.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_bridge_conditional(_ r: Recorder) {
    let a: Any = NSUUID()
    let u = a as? UUID
    _ = u
    r.record("compiles", true)
}
