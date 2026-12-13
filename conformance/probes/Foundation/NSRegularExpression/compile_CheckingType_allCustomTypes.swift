// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.allCustomTypes.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_allCustomTypes(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.allCustomTypes
    _ = value
    r.record("compiled", true)
}
