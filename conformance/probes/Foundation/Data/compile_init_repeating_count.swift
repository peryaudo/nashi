// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(repeating:count:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_repeating_count(_ r: Recorder) {
    let f: (UInt8, Int) -> Data = Data.init(repeating:count:)
    _ = f
    r.record("compiles", true)
}
