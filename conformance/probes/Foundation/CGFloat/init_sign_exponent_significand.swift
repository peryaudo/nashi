// SPDX-License-Identifier: Apache-2.0
// init(sign:exponent:significand:) and its edges.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_sign_exponent_significand(_ r: Recorder) {
    note(r, "minus6", CGFloat(sign: .minus, exponent: 2, significand: 1.5))
    note(r, "leastNonzero", CGFloat(sign: .plus, exponent: -1074, significand: 1))
    note(r, "overflow", CGFloat(sign: .plus, exponent: 1024, significand: 1))
    note(r, "minusOfMinus", CGFloat(sign: .minus, exponent: 0, significand: -1))
}
