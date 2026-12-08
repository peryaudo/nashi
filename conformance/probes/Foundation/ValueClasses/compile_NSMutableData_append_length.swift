// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.append(_:length:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_append_length(_ r: Recorder) {
    let f: (NSMutableData, UnsafeRawPointer, Int) -> Void = { $0.append($1, length: $2) }
    _ = f
    r.record("compiled", true)
}
