// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSMutableData.replaceBytes(in:withBytes:) takes an NSRange and a raw pointer.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_NSMutableData_replaceBytes(_ r: Recorder) {
    let f: (NSMutableData, NSRange, UnsafeRawPointer) -> Void = { $0.replaceBytes(in: $1, withBytes: $2) }
    _ = f
    r.record("compiles", true)
}
