// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.regularExpression.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_regularExpression(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.regularExpression
    _ = value
    r.record("compiled", true)
}
