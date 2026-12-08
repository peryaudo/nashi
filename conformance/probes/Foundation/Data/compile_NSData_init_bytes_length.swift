// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSData.init(bytes:length:) takes an optional raw pointer and a count.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_NSData_init_bytes_length(_ r: Recorder) {
    let f: (UnsafeRawPointer?, Int) -> NSData = { NSData(bytes: $0, length: $1) }
    _ = f
    r.record("compiles", true)
}
