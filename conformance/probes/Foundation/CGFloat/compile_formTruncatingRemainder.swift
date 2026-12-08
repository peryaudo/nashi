// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.formTruncatingRemainder(dividingBy:), mutating func formTruncatingRemainder(dividingBy other: CGFloat).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_formTruncatingRemainder(_ r: Recorder) {
    let f: (inout CGFloat, CGFloat) -> Void = { (x: inout CGFloat, y: CGFloat) in x.formTruncatingRemainder(dividingBy: y) }
    _ = f
    r.record("compiles", true)
}
