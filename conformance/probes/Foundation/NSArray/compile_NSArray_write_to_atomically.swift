// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.write(to:atomically:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_write_to_atomically(_ r: Recorder) {
    let f: (NSArray, URL, Bool) -> Bool = { $0.write(to: $1, atomically: $2) }
    _ = f
    r.record("compiled", true)
}
