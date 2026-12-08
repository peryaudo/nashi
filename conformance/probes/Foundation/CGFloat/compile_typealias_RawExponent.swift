// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.RawExponent, typealias RawExponent = UInt.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_typealias_RawExponent(_ r: Recorder) {
    let v: CGFloat.RawExponent = UInt(0)
    r.record("compiles", String(describing: type(of: v)))
}
