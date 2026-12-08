// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.Magnitude, typealias Magnitude = CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_typealias_Magnitude(_ r: Recorder) {
    let v: CGFloat.Magnitude = CGFloat(0)
    r.record("compiles", String(describing: type(of: v)))
}
