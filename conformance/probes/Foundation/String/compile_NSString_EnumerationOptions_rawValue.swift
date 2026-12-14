// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_NSString_EnumerationOptions_rawValue(_ r: Recorder) {
    let _: (NSString.EnumerationOptions) -> UInt = { $0.rawValue }
    r.record("compiled", true)
}
