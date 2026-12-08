// SPDX-License-Identifier: Apache-2.0
// formRemainder and formTruncatingRemainder on signed operands.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_remainder(_ r: Recorder) {
    var a = CGFloat(5); a.formRemainder(dividingBy: 3)
    var b = CGFloat(5); b.formTruncatingRemainder(dividingBy: 3)
    var c = CGFloat(-5); c.formRemainder(dividingBy: 3)
    var d = CGFloat(-5); d.formTruncatingRemainder(dividingBy: 3)
    note(r, "rem5by3", a)
    note(r, "trunc5by3", b)
    note(r, "remMinus5by3", c)
    note(r, "truncMinus5by3", d)
}
