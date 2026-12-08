// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_stride_distance_other(_ r: Recorder) {
    note(r, "distance", CGFloat(-2).distance(to: 0.25))
    note(r, "advanced", CGFloat(0.5).advanced(by: 0.25))
}
