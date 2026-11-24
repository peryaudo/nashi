// SPDX-License-Identifier: Apache-2.0
// Compile probe: init().
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_init(_ r: Recorder) {
    let f: () -> Data = Data.init
    _ = f
    r.record("compiles", true)
}
