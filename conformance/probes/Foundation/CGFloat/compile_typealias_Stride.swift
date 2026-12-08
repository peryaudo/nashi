// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.Stride, typealias Stride = CGFloat.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_typealias_Stride(_ r: Recorder) {
    let v: CGFloat.Stride = CGFloat(0)
    r.record("compiles", String(describing: type(of: v)))
}
