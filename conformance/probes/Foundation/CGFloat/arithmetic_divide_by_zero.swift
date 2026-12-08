// SPDX-License-Identifier: Apache-2.0
// Division by zero of either sign.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_divide_by_zero(_ r: Recorder) {
    note(r, "oneByZero", CGFloat(1) / CGFloat(0))
    note(r, "minusOneByZero", CGFloat(-1) / CGFloat(0))
    note(r, "oneByMinusZero", CGFloat(1) / CGFloat(-0.0))
    r.record("zeroByZeroIsNaN", (CGFloat(0) / CGFloat(0)).isNaN)
}
