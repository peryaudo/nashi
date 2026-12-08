// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.addProduct(_:_:), mutating func addProduct(_ lhs: CGFloat, _ rhs: CGFloat).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_addProduct(_ r: Recorder) {
    let f: (inout CGFloat, CGFloat, CGFloat) -> Void = { (x: inout CGFloat, a: CGFloat, b: CGFloat) in x.addProduct(a, b) }
    _ = f
    r.record("compiles", true)
}
