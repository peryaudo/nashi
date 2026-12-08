// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.append(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_append(_ r: Recorder) {
    let f: (NSMutableData, Data) -> Void = { $0.append($1) }
    _ = f
    r.record("compiled", true)
}
