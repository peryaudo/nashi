// SPDX-License-Identifier: Apache-2.0
// Remainders by zero and by or of infinity.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_remainder_edges(_ r: Recorder) {
    var a = CGFloat(3); a.formRemainder(dividingBy: 0)
    var b = CGFloat.infinity; b.formTruncatingRemainder(dividingBy: 3)
    var c = CGFloat(3); c.formRemainder(dividingBy: .infinity)
    var d = CGFloat(-0.0); d.formTruncatingRemainder(dividingBy: 2)
    r.record("byZeroIsNaN", a.isNaN)
    r.record("ofInfinityIsNaN", b.isNaN)
    note(r, "byInfinity", c)
    note(r, "minusZero", d)
}
