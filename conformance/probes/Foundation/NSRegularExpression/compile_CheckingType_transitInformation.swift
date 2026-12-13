// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.transitInformation.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_transitInformation(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.transitInformation
    _ = value
    r.record("compiled", true)
}
