// SPDX-License-Identifier: Apache-2.0
// distance(to:) and advanced(by:).
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_stride_distance_advanced(_ r: Recorder) {
    note(r, "distance", CGFloat(1).distance(to: 3.5))
    note(r, "advanced", CGFloat(1).advanced(by: -0.5))
    note(r, "distanceBack", CGFloat(3.5).distance(to: 1))
}
