// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.formSquareRoot(), mutating func formSquareRoot().
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_formSquareRoot(_ r: Recorder) {
    let f: (inout CGFloat) -> Void = { (x: inout CGFloat) in x.formSquareRoot() }
    _ = f
    r.record("compiles", true)
}
