// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.Base64DecodingOptions.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_Base64DecodingOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSData.Base64DecodingOptions = { NSData.Base64DecodingOptions(rawValue: $0) }
    _ = f
    r.record("compiled", true)
}
