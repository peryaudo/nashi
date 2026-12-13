// SPDX-License-Identifier: Apache-2.0
// Compile probe: class NSUUID.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_type_NSUUID(_ r: Recorder) {
    let c: NSUUID.Type = NSUUID.self
    r.record("compiles", c == NSUUID.self)
}
