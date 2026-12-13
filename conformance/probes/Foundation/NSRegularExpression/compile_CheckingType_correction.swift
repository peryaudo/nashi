// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.correction.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_correction(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.correction
    _ = value
    r.record("compiled", true)
}
