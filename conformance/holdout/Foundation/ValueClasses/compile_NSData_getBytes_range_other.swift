// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.getBytes(_:range:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_getBytes_range_other(_ r: Recorder) {
    let f: (NSData) -> (UnsafeMutableRawPointer, NSRange) -> Void = NSData.getBytes(_:range:)
    _ = f
    r.record("compiled", true)
}
