// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.endIndex: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_endIndex(_ r: Recorder) {
    let f: (NSData) -> Int = { $0.endIndex }
    _ = f
    r.record("compiled", true)
}
