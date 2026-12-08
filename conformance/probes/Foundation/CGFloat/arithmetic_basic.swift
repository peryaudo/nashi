// SPDX-License-Identifier: Apache-2.0
// The four operators on ordinary values.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_basic(_ r: Recorder) {
    note(r, "add", CGFloat(1.5) + CGFloat(2.25))
    note(r, "subtract", CGFloat(5) - CGFloat(7.5))
    note(r, "multiply", CGFloat(1.5) * CGFloat(-4))
    note(r, "divide", CGFloat(1) / CGFloat(3))
}
