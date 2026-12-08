// SPDX-License-Identifier: Apache-2.0
// 0.1 + 0.2 rounds as Double does.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_tenth_sum(_ r: Recorder) {
    note(r, "sum", CGFloat(0.1) + CGFloat(0.2))
    r.record("equalsPointThree", CGFloat(0.1) + CGFloat(0.2) == CGFloat(0.3))
}
