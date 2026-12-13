// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.date.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_date(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.date
    _ = value
    r.record("compiled", true)
}
