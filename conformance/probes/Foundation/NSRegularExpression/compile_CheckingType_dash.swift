// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.CheckingType.dash.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_CheckingType_dash(_ r: Recorder) {
    let value: NSTextCheckingResult.CheckingType = NSTextCheckingResult.CheckingType.dash
    _ = value
    r.record("compiled", true)
}
