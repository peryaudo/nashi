// SPDX-License-Identifier: Apache-2.0
// addProduct(_:_:) rounds once (fused).
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_add_product(_ r: Recorder) {
    let e = CGFloat(sign: .plus, exponent: -30, significand: 1)
    var x = CGFloat(-1)
    x.addProduct(1 + e, 1 - e)
    note(r, "fused", x)
    note(r, "separate", CGFloat(-1) + (1 + e) * (1 - e))
}
