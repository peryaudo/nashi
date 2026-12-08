// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_arithmetic_basic_other(_ r: Recorder) {
    note(r, "add", CGFloat(7.25) + CGFloat(0.125))
    note(r, "divide", CGFloat(10) / CGFloat(4))
    note(r, "multiply", CGFloat(-3) * CGFloat(-3))
    note(r, "subtract", CGFloat(0.3) - CGFloat(0.1))
}
