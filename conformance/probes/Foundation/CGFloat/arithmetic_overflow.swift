// SPDX-License-Identifier: Apache-2.0
// Overflow to infinity and underflow to zero.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_overflow(_ r: Recorder) {
    note(r, "greatestTimesTwo", CGFloat.greatestFiniteMagnitude * 2)
    note(r, "leastNonzeroHalf", CGFloat.leastNonzeroMagnitude / 2)
    note(r, "minusLeastNonzeroHalf", -CGFloat.leastNonzeroMagnitude / 2)
}
