// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.bytes in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_bytes_other(_ r: Recorder) {
    let f: KeyPath<NSData, UnsafeRawPointer> = \NSData.bytes
    _ = f
    r.record("compiled", true)
}
