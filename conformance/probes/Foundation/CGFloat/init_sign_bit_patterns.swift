// SPDX-License-Identifier: Apache-2.0
// init(sign:exponentBitPattern:significandBitPattern:).
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_sign_bit_patterns(_ r: Recorder) {
    note(r, "one", CGFloat(sign: .plus, exponentBitPattern: 1023, significandBitPattern: 0))
    note(r, "minusSubnormal", CGFloat(sign: .minus, exponentBitPattern: 0, significandBitPattern: 1))
    note(r, "infinity", CGFloat(sign: .plus, exponentBitPattern: 2047, significandBitPattern: 0))
    r.record("nanBits", CGFloat(sign: .plus, exponentBitPattern: 2047, significandBitPattern: 1 << 51).bitPattern)
}
