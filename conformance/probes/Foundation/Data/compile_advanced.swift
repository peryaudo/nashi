// SPDX-License-Identifier: Apache-2.0
// Compile probe: advanced(by:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_advanced(_ r: Recorder) {
    let f: (Data, Int) -> Data = { $0.advanced(by: $1) }
    _ = f
    r.record("compiles", true)
}
