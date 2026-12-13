// SPDX-License-Identifier: Apache-2.0
// Compile: coding and copying calls.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_coding_calls(_ r: Recorder) {
    func f(_ c: NSCoder, _ x: NSRegularExpression, _ m: NSTextCheckingResult) {
        x.encode(with: c)
        m.encode(with: c)
        _ = NSRegularExpression(coder: c)
        _ = NSTextCheckingResult(coder: c)
        _ = x.copy()
        _ = m.copy()
    }
    _ = f
    r.record("compiled", true)
}
