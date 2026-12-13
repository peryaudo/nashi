// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.init().
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init(_ r: Recorder) {
    let o = NSUUID()
    _ = o
    r.record("compiles", true)
}
