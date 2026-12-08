// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(bytesNoCopy:length:freeWhenDone:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_bytesNoCopy_length_freeWhenDone(_ r: Recorder) {
    let f: (UnsafeMutableRawPointer, Int, Bool) -> NSData = { NSData(bytesNoCopy: $0, length: $1, freeWhenDone: $2) }
    _ = f
    r.record("compiled", true)
}
