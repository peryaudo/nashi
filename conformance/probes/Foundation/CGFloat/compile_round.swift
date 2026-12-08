// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.round(_:), mutating func round(_ rule: FloatingPointRoundingRule).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_round(_ r: Recorder) {
    let f: (inout CGFloat, FloatingPointRoundingRule) -> Void = { (x: inout CGFloat, rule: FloatingPointRoundingRule) in x.round(rule) }
    _ = f
    r.record("compiles", true)
}
