// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.init(length:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_init_length(_ r: Recorder) {
    let f: (Int) -> NSMutableData? = { NSMutableData(length: $0) }
    _ = f
    r.record("compiled", true)
}
