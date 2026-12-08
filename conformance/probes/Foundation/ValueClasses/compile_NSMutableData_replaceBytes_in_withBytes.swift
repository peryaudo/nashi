// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.replaceBytes(in:withBytes:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_replaceBytes_in_withBytes(_ r: Recorder) {
    let f: (NSMutableData, NSRange, UnsafeRawPointer) -> Void = { $0.replaceBytes(in: $1, withBytes: $2) }
    _ = f
    r.record("compiled", true)
}
