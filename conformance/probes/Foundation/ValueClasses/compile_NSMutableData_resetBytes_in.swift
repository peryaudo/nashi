// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData.resetBytes(in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_resetBytes_in(_ r: Recorder) {
    let f: (NSMutableData, NSRange) -> Void = { $0.resetBytes(in: $1) }
    _ = f
    r.record("compiled", true)
}
