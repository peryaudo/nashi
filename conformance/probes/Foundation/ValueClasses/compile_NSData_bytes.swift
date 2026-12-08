// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.bytes: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_bytes(_ r: Recorder) {
    let f: (NSData) -> UnsafeRawPointer = { $0.bytes }
    _ = f
    r.record("compiled", true)
}
