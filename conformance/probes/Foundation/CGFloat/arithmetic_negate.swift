// SPDX-License-Identifier: Apache-2.0
// negate() and prefix minus, zeros and NaN included.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_negate(_ r: Recorder) {
    var z = CGFloat(0)
    z.negate()
    note(r, "negatedZero", z)
    note(r, "minusOnePointFive", -CGFloat(1.5))
    var n = CGFloat.nan
    n.negate()
    r.record("negatedNanSign", String(describing: n.sign))
    r.record("prefixNanSign", String(describing: (-CGFloat.nan).sign))
}
