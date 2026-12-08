// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.*=(_:_:), static func *= (lhs: inout CGFloat, rhs: CGFloat).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_operator_multiply_assign(_ r: Recorder) {
    let f: (inout CGFloat, CGFloat) -> Void = { (a: inout CGFloat, b: CGFloat) in a *= b }
    _ = f
    r.record("compiles", true)
}
