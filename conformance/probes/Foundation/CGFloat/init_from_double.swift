// SPDX-License-Identifier: Apache-2.0
// init(_: Double) keeps the bits.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_from_double(_ r: Recorder) {
    note(r, "tenth", CGFloat(Double(0.1)))
    r.record("sameBits", CGFloat(Double(0.1)).bitPattern == UInt(Double(0.1).bitPattern))
    note(r, "minusZero", CGFloat(Double(-0.0)))
}
