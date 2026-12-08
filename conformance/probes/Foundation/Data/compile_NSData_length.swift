// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSData.length is an Int.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_NSData_length(_ r: Recorder) {
    let f: (NSData) -> Int = { $0.length }
    _ = f
    r.record("compiles", true)
}
