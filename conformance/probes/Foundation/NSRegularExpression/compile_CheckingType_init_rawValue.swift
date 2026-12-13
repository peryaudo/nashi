// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_init_rawValue(_ r: Recorder) {
    let f: (UInt64) -> NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
