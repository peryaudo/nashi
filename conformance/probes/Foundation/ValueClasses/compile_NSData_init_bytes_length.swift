// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(bytes:length:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_bytes_length(_ r: Recorder) {
    let f: (UnsafeRawPointer?, Int) -> NSData = { NSData(bytes: $0, length: $1) }
    _ = f
    r.record("compiled", true)
}
