// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.negate(), mutating func negate().
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_negate(_ r: Recorder) {
    let f: (inout CGFloat) -> Void = { (x: inout CGFloat) in x.negate() }
    _ = f
    r.record("compiles", true)
}
