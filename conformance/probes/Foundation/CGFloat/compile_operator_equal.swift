// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.==(_:_:), static func == (lhs: CGFloat, rhs: CGFloat) -> Bool.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_operator_equal(_ r: Recorder) {
    let f: (CGFloat, CGFloat) -> Bool = { (a: CGFloat, b: CGFloat) -> Bool in a == b }
    _ = f
    r.record("compiles", true)
}
