// SPDX-License-Identifier: Apache-2.0
// distance(to:) and advanced(by:) with infinity and NaN.
import Foundation
import ProbeKit

private func note(_ r: Recorder, _ key: String, _ x: CGFloat) {
    r.record(key + "Bits", x.bitPattern)
    r.record(key, String(Double(bitPattern: UInt64(x.bitPattern))))
}

func probe_Foundation_CGFloat_stride_nonfinite(_ r: Recorder) {
    note(r, "toInfinity", CGFloat(1).distance(to: .infinity))
    r.record("byNanIsNaN", CGFloat(1).advanced(by: .nan).isNaN)
    r.record("infinityToInfinityIsNaN", CGFloat.infinity.distance(to: .infinity).isNaN)
}
