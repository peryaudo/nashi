// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.RawSignificand, typealias RawSignificand = UInt.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_typealias_RawSignificand(_ r: Recorder) {
    let v: CGFloat.RawSignificand = UInt(0)
    r.record("compiles", String(describing: type(of: v)))
}
