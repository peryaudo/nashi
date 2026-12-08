// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.replaceBytes(in:withBytes:length:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_replaceBytes_in_withBytes_length(_ r: Recorder) {
    let f: (NSMutableData, NSRange, UnsafeRawPointer?, Int) -> Void = { $0.replaceBytes(in: $1, withBytes: $2, length: $3) }
    _ = f
    r.record("compiled", true)
}
