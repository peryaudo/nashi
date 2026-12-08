// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.write(to:atomically:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_write_to_atomically(_ r: Recorder) {
    let f: (NSData, URL, Bool) -> Bool = { $0.write(to: $1, atomically: $2) }
    _ = f
    r.record("compiled", true)
}
