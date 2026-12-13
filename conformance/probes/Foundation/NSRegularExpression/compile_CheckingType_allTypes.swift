// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.allTypes.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_allTypes(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.allTypes
    _ = value
    r.record("compiled", true)
}
