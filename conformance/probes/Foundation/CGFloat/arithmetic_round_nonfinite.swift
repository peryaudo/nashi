// SPDX-License-Identifier: Apache-2.0
// round(_:) on infinity, NaN, and a value that rounds to -0.
import Foundation
import ProbeKit

private let rules: [(String, FloatingPointRoundingRule)] = [
    ("toNearestOrAwayFromZero", .toNearestOrAwayFromZero),
    ("toNearestOrEven", .toNearestOrEven),
    ("up", .up),
    ("down", .down),
    ("towardZero", .towardZero),
    ("awayFromZero", .awayFromZero),
]

private func roundAll(_ r: Recorder, _ prefix: String, _ x: CGFloat) {
    for (name, rule) in rules {
        var y = x
        y.round(rule)
        r.record(prefix + "." + name, String(Double(bitPattern: UInt64(y.bitPattern))))
        r.record(prefix + "." + name + "Bits", y.bitPattern)
    }
}

func probe_Foundation_CGFloat_arithmetic_round_nonfinite(_ r: Recorder) {
    roundAll(r, "infinity", CGFloat.infinity)
    roundAll(r, "-0.4", CGFloat(-0.4))
    var n = CGFloat.nan
    n.round(.up)
    r.record("nanIsNaN", n.isNaN)
}
