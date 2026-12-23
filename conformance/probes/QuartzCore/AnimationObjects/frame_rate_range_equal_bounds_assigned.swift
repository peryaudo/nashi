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
func probe_QuartzCore_AnimationObjects_frame_rate_range_equal_bounds_assigned(_ r: Recorder) {
    let a = CABasicAnimation()
    a.preferredFrameRateRange = CAFrameRateRange(minimum: 48, maximum: 48)
    r.record("unpreferred", range(a.preferredFrameRateRange))
    a.preferredFrameRateRange = CAFrameRateRange(minimum: 24, maximum: 24, preferred: 24)
    r.record("preferred", range(a.preferredFrameRateRange))
}
