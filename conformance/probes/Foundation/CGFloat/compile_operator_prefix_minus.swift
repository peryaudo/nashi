// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.-(_:), static prefix func - (operand: CGFloat) -> CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_operator_prefix_minus(_ r: Recorder) {
    let f: (CGFloat) -> CGFloat = { (a: CGFloat) -> CGFloat in -a }
    _ = f
    r.record("compiles", true)
}
