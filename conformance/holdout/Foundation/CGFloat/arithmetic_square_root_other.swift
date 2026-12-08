// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_square_root_other(_ r: Recorder) {
    var a = CGFloat(9); a.formSquareRoot()
    var b = CGFloat(0.25); b.formSquareRoot()
    var c = CGFloat.leastNonzeroMagnitude; c.formSquareRoot()
    note(r, "nine", a)
    note(r, "quarter", b)
    note(r, "leastNonzero", c)
}
