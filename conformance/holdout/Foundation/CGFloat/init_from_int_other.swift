// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_from_int_other(_ r: Recorder) {
    note(r, "2pow53plus3", CGFloat(Int(9_007_199_254_740_995)))
    note(r, "minusOne", CGFloat(Int(-1)))
}
