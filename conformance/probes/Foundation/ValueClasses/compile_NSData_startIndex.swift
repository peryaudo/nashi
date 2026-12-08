// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.startIndex: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_startIndex(_ r: Recorder) {
    let f: (NSData) -> Int = { $0.startIndex }
    _ = f
    r.record("compiled", true)
}
