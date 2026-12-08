// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.formRemainder(dividingBy:), mutating func formRemainder(dividingBy other: CGFloat).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_formRemainder(_ r: Recorder) {
    let f: (inout CGFloat, CGFloat) -> Void = { (x: inout CGFloat, y: CGFloat) in x.formRemainder(dividingBy: y) }
    _ = f
    r.record("compiles", true)
}
