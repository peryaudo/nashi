// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_type_CheckingType(_ r: Recorder) {
    let type: NSTextCheckingResult.CheckingType.Type = NSTextCheckingResult.CheckingType.self
    _ = type
    r.record("compiled", true)
}
