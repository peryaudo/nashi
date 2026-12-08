// SPDX-License-Identifier: Apache-2.0
// formSquareRoot() on ordinary and edge values.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_square_root(_ r: Recorder) {
    var a = CGFloat(2); a.formSquareRoot()
    var b = CGFloat(4); b.formSquareRoot()
    var c = CGFloat(-1); c.formSquareRoot()
    var d = CGFloat(-0.0); d.formSquareRoot()
    var e = CGFloat.infinity; e.formSquareRoot()
    note(r, "two", a)
    note(r, "four", b)
    r.record("minusOneIsNaN", c.isNaN)
    note(r, "minusZero", d)
    note(r, "infinity", e)
}
