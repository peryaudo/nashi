// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.ReadingOptions.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_ReadingOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSData.ReadingOptions = { NSData.ReadingOptions(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
