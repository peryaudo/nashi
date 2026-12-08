// SPDX-License-Identifier: Apache-2.0
// Equality and order of ordinary values.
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

func probe_Foundation_CGFloat_compare_basic(_ r: Recorder) {
    compare(r, "1,2", 1, 2)
    compare(r, "2,2", 2, 2)
    compare(r, "2,1", 2, 1)
}
