// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.allSystemTypes.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_allSystemTypes(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.allSystemTypes
    _ = value
    r.record("compiled", true)
}
