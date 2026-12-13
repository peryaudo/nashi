// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.quote.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_quote(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.quote
    _ = value
    r.record("compiled", true)
}
