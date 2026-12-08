// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.NativeType, typealias NativeType = Double.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_typealias_NativeType(_ r: Recorder) {
    let v: CGFloat.NativeType = Double(0)
    r.record("compiles", String(describing: type(of: v)))
}
