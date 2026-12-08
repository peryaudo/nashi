// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.init(data:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_init_data(_ r: Recorder) {
    let f: (Data) -> NSData = { NSData(data: $0) }
    _ = f
    r.record("compiled", true)
}
