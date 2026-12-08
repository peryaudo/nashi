// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.ReadingOptions.uncachedRead: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_ReadingOptions_uncachedRead(_ r: Recorder) {
    let f: NSData.ReadingOptions = .uncachedRead
    _ = f
    r.record("compiled", true)
}
