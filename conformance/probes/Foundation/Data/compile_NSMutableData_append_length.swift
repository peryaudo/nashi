// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSMutableData.append(_:length:) takes a raw pointer and a count.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_NSMutableData_append_length(_ r: Recorder) {
    let f: (NSMutableData, UnsafeRawPointer, Int) -> Void = { $0.append($1, length: $2) }
    _ = f
    r.record("compiles", true)
}
