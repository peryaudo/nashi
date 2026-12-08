// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.-(_:_:), static func - (lhs: CGFloat, rhs: CGFloat) -> CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_operator_subtract(_ r: Recorder) {
    let f: (CGFloat, CGFloat) -> CGFloat = { (a: CGFloat, b: CGFloat) -> CGFloat in a - b }
    _ = f
    r.record("compiles", true)
}
