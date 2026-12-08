// SPDX-License-Identifier: Apache-2.0
// init(bitPattern:) and bitPattern round trip.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_init_bitpattern(_ r: Recorder) {
    note(r, "onePointFive", CGFloat(bitPattern: 0x3FF8_0000_0000_0000))
    note(r, "minusZero", CGFloat(bitPattern: 0x8000_0000_0000_0000))
    r.record("roundTrip", CGFloat(bitPattern: 0x4009_21FB_5444_2D18).bitPattern)
}
