// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_sign_exponent_significand_other(_ r: Recorder) {
    note(r, "ten", CGFloat(sign: .plus, exponent: 3, significand: 1.25))
    note(r, "minus1.5", CGFloat(sign: .minus, exponent: -1, significand: 3))
}
