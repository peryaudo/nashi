// SPDX-License-Identifier: Apache-2.0
// The compound assignment operators in sequence.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_compound(_ r: Recorder) {
    var x = CGFloat(1)
    x += 2
    note(r, "afterAdd", x)
    x *= 3
    note(r, "afterMultiply", x)
    x -= 0.5
    note(r, "afterSubtract", x)
    x /= 2
    note(r, "afterDivide", x)
}
