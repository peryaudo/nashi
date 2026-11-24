// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(count:).
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_count(_ r: Recorder) {
    let f: (Int) -> Data = Data.init(count:)
    _ = f
    r.record("compiles", true)
}
