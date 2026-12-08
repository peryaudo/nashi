// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.setData(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_setData(_ r: Recorder) {
    let f: (NSMutableData, Data) -> Void = { $0.setData($1) }
    _ = f
    r.record("compiled", true)
}
