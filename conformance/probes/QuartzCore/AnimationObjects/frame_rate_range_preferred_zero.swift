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
func probe_QuartzCore_AnimationObjects_frame_rate_range_preferred_zero(_ r: Recorder) {
    let none = CAFrameRateRange(minimum: 30, maximum: 60)
    let zero = CAFrameRateRange(minimum: 30, maximum: 60, preferred: 0)
    let some = CAFrameRateRange(minimum: 30, maximum: 60, preferred: 45)
    r.record("none", range(none))
    r.record("zero", range(zero))
    r.record("some", range(some))
    r.record("equal", [none == zero, none == some])
    let a = CABasicAnimation()
    a.preferredFrameRateRange = some
    r.record("stored", range(a.preferredFrameRateRange))
    a.preferredFrameRateRange = zero
    r.record("storedZero", range(a.preferredFrameRateRange))
}
