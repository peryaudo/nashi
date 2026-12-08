// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_bitpattern_other(_ r: Recorder) {
    note(r, "two", CGFloat(bitPattern: 0x4000_0000_0000_0000))
    note(r, "leastNonzero", CGFloat(bitPattern: 1))
}
