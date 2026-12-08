// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.ReadingOptions.mappedIfSafe: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_ReadingOptions_mappedIfSafe(_ r: Recorder) {
    let f: NSData.ReadingOptions = .mappedIfSafe
    _ = f
    r.record("compiled", true)
}
