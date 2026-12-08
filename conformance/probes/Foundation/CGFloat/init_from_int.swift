// SPDX-License-Identifier: Apache-2.0
// init(_: Int) rounds integers Double cannot hold.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_from_int(_ r: Recorder) {
    note(r, "max", CGFloat(Int.max))
    note(r, "min", CGFloat(Int.min))
    note(r, "2pow53plus1", CGFloat(Int(9_007_199_254_740_993)))
}
