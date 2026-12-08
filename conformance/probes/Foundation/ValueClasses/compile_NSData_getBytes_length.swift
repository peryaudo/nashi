// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.getBytes(_:length:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_getBytes_length(_ r: Recorder) {
    let f: (NSData, UnsafeMutableRawPointer, Int) -> Void = { $0.getBytes($1, length: $2) }
    _ = f
    r.record("compiled", true)
}
