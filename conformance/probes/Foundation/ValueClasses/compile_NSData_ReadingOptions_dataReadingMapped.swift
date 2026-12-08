// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.ReadingOptions.dataReadingMapped: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_ReadingOptions_dataReadingMapped(_ r: Recorder) {
    let f: NSData.ReadingOptions = .dataReadingMapped
    _ = f
    r.record("compiled", true)
}
