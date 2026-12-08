// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.subscript(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_subscript(_ r: Recorder) {
    let f: (NSData, Int) -> UInt8 = { $0[$1] }
    _ = f
    r.record("compiled", true)
}
