// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.getBytes(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_getBytes(_ r: Recorder) {
    let f: (NSData, UnsafeMutableRawPointer) -> Void = { $0.getBytes($1) }
    _ = f
    r.record("compiled", true)
}
