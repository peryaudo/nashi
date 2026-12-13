// SPDX-License-Identifier: Apache-2.0
// Compile probe: the bridge from UUID to NSUUID.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_bridge_to_object(_ r: Recorder) {
    let o = UUID() as NSUUID
    _ = o
    r.record("compiles", true)
}
