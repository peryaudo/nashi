// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat.RawSignificand, typealias RawSignificand = UInt64.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_compile_typealias_RawSignificand(_ r: Recorder) {
    let v: CGFloat.RawSignificand = UInt64(0)
    r.record("compiles", String(describing: type(of: v)))
}
