// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(bytesNoCopy:length:deallocator:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_bytesNoCopy_length_deallocator(_ r: Recorder) {
    let f: (UnsafeMutableRawPointer, Int, ((UnsafeMutableRawPointer, Int) -> Void)?) -> NSData = {
        NSData(bytesNoCopy: $0, length: $1, deallocator: $2)
    }
    _ = f
    r.record("compiled", true)
}
