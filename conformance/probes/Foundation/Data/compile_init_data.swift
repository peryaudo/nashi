// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(_:) with a Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init_data(_ r: Recorder) {
    let f: (Data) -> Data = Data.init(_:)
    _ = f
    r.record("compiles", true)
}
