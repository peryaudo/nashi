// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.replacement.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_replacement(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.replacement
    _ = value
    r.record("compiled", true)
}
