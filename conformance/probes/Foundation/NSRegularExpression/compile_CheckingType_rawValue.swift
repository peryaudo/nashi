// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_rawValue(_ r: Recorder) {
    let path: KeyPath<NSTextCheckingResult.CheckingType, UInt64> = \NSTextCheckingResult.CheckingType.rawValue
    _ = path
    r.record("compiled", true)
}
