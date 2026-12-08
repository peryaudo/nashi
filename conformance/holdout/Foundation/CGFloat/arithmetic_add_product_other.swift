// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_add_product_other(_ r: Recorder) {
    var x = CGFloat(1)
    x.addProduct(2, 3)
    note(r, "seven", x)
    var y = CGFloat.infinity
    y.addProduct(0, 1)
    note(r, "infinity", y)
}
