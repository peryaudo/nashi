// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSTextCheckingResult.supportsSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_compile_result_supportsSecureCoding(_ r: Recorder) {
    let value: Bool = NSTextCheckingResult.supportsSecureCoding
    _ = value
    r.record("compiled", true)
}
