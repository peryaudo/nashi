// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_compound_other(_ r: Recorder) {
    var x = CGFloat(10)
    x /= 4
    note(r, "afterDivide", x)
    x -= 3
    note(r, "afterSubtract", x)
    x *= -2
    note(r, "afterMultiply", x)
}
