// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.getBytes(_:length:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_getBytes_length_other(_ r: Recorder) {
    let f: (NSData) -> (UnsafeMutableRawPointer, Int) -> Void = NSData.getBytes(_:length:)
    _ = f
    r.record("compiled", true)
}
