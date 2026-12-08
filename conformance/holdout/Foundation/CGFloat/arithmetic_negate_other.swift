// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_negate_other(_ r: Recorder) {
    var x = CGFloat(-3.5)
    x.negate()
    note(r, "negated", x)
    note(r, "prefixMinusZero", -CGFloat(-0.0))
}
