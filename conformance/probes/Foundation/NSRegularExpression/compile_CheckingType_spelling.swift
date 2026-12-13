// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.spelling.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_spelling(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.spelling
    _ = value
    r.record("compiled", true)
}
