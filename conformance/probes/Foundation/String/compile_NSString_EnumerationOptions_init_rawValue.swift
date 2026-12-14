// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_init_rawValue(_ r: Recorder) {
    let _: (UInt) -> NSString.EnumerationOptions = NSString.EnumerationOptions.init(rawValue:)
    r.record("compiled", true)
}
