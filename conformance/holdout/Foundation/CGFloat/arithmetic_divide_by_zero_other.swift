// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_divide_by_zero_other(_ r: Recorder) {
    note(r, "infinityByZero", CGFloat.infinity / CGFloat(0))
    note(r, "minusTwoByMinusZero", CGFloat(-2) / CGFloat(-0.0))
}
