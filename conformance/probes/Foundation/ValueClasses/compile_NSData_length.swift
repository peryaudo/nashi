// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.length: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_length(_ r: Recorder) {
    let f: (NSData) -> Int = { $0.length }
    _ = f
    r.record("compiled", true)
}
