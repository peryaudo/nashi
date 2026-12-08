// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.init(capacity:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_init_capacity(_ r: Recorder) {
    let f: (Int) -> NSMutableData? = { NSMutableData(capacity: $0) }
    _ = f
    r.record("compiled", true)
}
