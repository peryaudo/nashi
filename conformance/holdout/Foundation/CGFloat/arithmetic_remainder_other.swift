// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_remainder_other(_ r: Recorder) {
    var a = CGFloat(7.5); a.formRemainder(dividingBy: 2)
    var b = CGFloat(-7.5); b.formTruncatingRemainder(dividingBy: 2)
    note(r, "rem", a)
    note(r, "trunc", b)
}
