// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.write(toFile:atomically:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_write_toFile_atomically(_ r: Recorder) {
    let f: (NSData, String, Bool) -> Bool = { $0.write(toFile: $1, atomically: $2) }
    _ = f
    r.record("compiled", true)
}
