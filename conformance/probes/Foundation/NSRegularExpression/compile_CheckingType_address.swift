// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.address.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_address(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.address
    _ = value
    r.record("compiled", true)
}
