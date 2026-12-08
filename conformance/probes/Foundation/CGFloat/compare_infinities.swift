// SPDX-License-Identifier: Apache-2.0
// Infinities against the greatest finite values.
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

func probe_Foundation_CGFloat_compare_infinities(_ r: Recorder) {
    compare(r, "inf,greatest", .infinity, .greatestFiniteMagnitude)
    compare(r, "-inf,-greatest", -.infinity, -.greatestFiniteMagnitude)
    compare(r, "inf,inf", .infinity, .infinity)
}
