// SPDX-License-Identifier: Apache-2.0
// 0 and -0 compare equal.
import Foundation
import ProbeKit

private func compare(_ r: Recorder, _ key: String, _ a: CGFloat, _ b: CGFloat) {
    r.record(key + ".==", a == b)
    r.record(key + ".<", a < b)
    r.record(key + ".isEqual", a.isEqual(to: b))
    r.record(key + ".isLess", a.isLess(than: b))
    r.record(key + ".isLessThanOrEqualTo", a.isLessThanOrEqualTo(b))
    r.record(key + ".>=", a >= b)
}

func probe_Foundation_CGFloat_compare_zero_signs(_ r: Recorder) {
    compare(r, "-0,0", -0.0, 0)
    compare(r, "0,-0", 0, -0.0)
}
