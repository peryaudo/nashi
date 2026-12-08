// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.description: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_description(_ r: Recorder) {
    let f: (NSData) -> String = { $0.description }
    _ = f
    r.record("compiled", true)
}
