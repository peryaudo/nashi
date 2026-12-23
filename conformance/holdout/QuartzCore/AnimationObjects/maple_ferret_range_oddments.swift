// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

private func range(_ value: CAFrameRateRange) -> [String: Any] {
    ["minimum": value.minimum, "maximum": value.maximum,
     "preferred": value.preferred.map { [$0] } ?? []]
}

@MainActor
func probe_QuartzCore_AnimationObjects_maple_ferret_range_oddments(_ r: Recorder) {
    let a = CAFrameRateRange(minimum: 24, maximum: 24, preferred: 24)
    let b = CAFrameRateRange(minimum: 0, maximum: 0)
    var c = CAFrameRateRange(minimum: 10, maximum: 80, preferred: 40)
    c.preferred = nil
    r.record("a", range(a))
    r.record("b", range(b))
    r.record("c", range(c))
    r.record("equal", [b == CAFrameRateRange(), b == CAFrameRateRange.default,
                       c == CAFrameRateRange(minimum: 10, maximum: 80)])
    let g = CAAnimationGroup()
    g.preferredFrameRateRange = a
    r.record("stored", range(g.preferredFrameRateRange))
}
