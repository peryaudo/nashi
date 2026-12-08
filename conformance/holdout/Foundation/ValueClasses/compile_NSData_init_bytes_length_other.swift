// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(bytes:length:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_bytes_length_other(_ r: Recorder) {
    let f: (UnsafeRawPointer?, Int) -> NSData = NSData.init(bytes:length:)
    _ = f
    r.record("compiled", true)
}
