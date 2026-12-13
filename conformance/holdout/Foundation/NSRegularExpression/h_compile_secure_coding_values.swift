// SPDX-License-Identifier: Apache-2.0
// Compile: supportsSecureCoding of both classes read.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_secure_coding_values(_ r: Recorder) {
    func f() -> [Bool] { [NSRegularExpression.supportsSecureCoding, NSTextCheckingResult.supportsSecureCoding] }
    _ = f
    r.record("compiled", true)
}
