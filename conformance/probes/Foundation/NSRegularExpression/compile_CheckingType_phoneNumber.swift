// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.phoneNumber.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_phoneNumber(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.phoneNumber
    _ = value
    r.record("compiled", true)
}
