// SPDX-License-Identifier: Apache-2.0
// round(_:) with every rule on -2.5.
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

func probe_Foundation_CGFloat_arithmetic_round_negative(_ r: Recorder) {
    roundAll(r, "-2.5", CGFloat(-2.5))
}
