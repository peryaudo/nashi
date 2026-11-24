// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(capacity:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_capacity(_ r: Recorder) {
    let f: (Int) -> Data = Data.init(capacity:)
    _ = f
    r.record("compiles", true)
}
