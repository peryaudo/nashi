// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_magnitude_other(_ r: Recorder) {
    note(r, "plus", CGFloat(4.5).magnitude)
    note(r, "minusLeastNonzero", (-CGFloat.leastNonzeroMagnitude).magnitude)
}
