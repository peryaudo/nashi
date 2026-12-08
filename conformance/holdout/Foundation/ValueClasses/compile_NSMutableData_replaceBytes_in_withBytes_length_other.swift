// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.replaceBytes(in:withBytes:length:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_replaceBytes_in_withBytes_length_other(_ r: Recorder) {
    let f: (NSMutableData) -> (NSRange, UnsafeRawPointer?, Int) -> Void = NSMutableData.replaceBytes(in:withBytes:length:)
    _ = f
    r.record("compiled", true)
}
