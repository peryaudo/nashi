// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.ReadingOptions.uncached: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_ReadingOptions_uncached(_ r: Recorder) {
    let f: NSData.ReadingOptions = .uncached
    _ = f
    r.record("compiled", true)
}
