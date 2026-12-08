// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.increaseLength(by:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_increaseLength_by(_ r: Recorder) {
    let f: (NSMutableData, Int) -> Void = { $0.increaseLength(by: $1) }
    _ = f
    r.record("compiled", true)
}
