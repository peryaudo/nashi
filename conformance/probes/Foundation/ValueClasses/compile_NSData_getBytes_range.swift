// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.getBytes(_:range:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_getBytes_range(_ r: Recorder) {
    let f: (NSData, UnsafeMutableRawPointer, NSRange) -> Void = { $0.getBytes($1, range: $2) }
    _ = f
    r.record("compiled", true)
}
