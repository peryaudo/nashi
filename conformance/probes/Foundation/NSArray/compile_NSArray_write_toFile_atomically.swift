// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.write(toFile:atomically:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_write_toFile_atomically(_ r: Recorder) {
    let f: (NSArray, String, Bool) -> Bool = { $0.write(toFile: $1, atomically: $2) }
    _ = f
    r.record("compiled", true)
}
