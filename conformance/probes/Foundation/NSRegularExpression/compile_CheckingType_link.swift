// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.link.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_link(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.link
    _ = value
    r.record("compiled", true)
}
