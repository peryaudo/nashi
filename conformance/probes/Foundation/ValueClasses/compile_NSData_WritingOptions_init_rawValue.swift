// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.WritingOptions.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_WritingOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSData.WritingOptions = { NSData.WritingOptions(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
