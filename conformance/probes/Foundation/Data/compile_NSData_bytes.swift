// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSData.bytes is a non-optional raw pointer.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_NSData_bytes(_ r: Recorder) {
    let f: (NSData) -> UnsafeRawPointer = { $0.bytes }
    _ = f
    r.record("compiles", true)
}
