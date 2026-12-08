// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.isEqual(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_isEqual_to(_ r: Recorder) {
    let f: (NSData, Data) -> Bool = { $0.isEqual(to: $1) }
    _ = f
    r.record("compiled", true)
}
