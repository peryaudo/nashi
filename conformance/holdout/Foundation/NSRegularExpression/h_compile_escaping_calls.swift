// SPDX-License-Identifier: Apache-2.0
// Compile: the escaping methods called.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_escaping_calls(_ r: Recorder) {
    func f(_ s: String) -> [String] { [NSRegularExpression.escapedPattern(for: s), NSRegularExpression.escapedTemplate(for: s)] }
    _ = f
    r.record("compiled", true)
}
