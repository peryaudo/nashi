// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.Exponent, typealias Exponent = Int.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_typealias_Exponent(_ r: Recorder) {
    let v: CGFloat.Exponent = Int(0)
    r.record("compiles", String(describing: type(of: v)))
}
