// SPDX-License-Identifier: Apache-2.0
// Compile: replacementString called.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_h_compile_replacement_call(_ r: Recorder) {
    func f(_ x: NSRegularExpression, _ m: NSTextCheckingResult) -> String {
        x.replacementString(for: m, in: "", offset: 0, template: "")
    }
    _ = f
    r.record("compiled", true)
}
