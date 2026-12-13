// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_type_IndexPath(_ r: Recorder) {
    let t: IndexPath.Type = IndexPath.self
    _ = t
    r.record("compiles", true)
}
