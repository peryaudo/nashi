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
func probe_QuartzCore_AnimationObjects_frame_rate_range_inverted_assigned(_ r: Recorder) {
    let a = CABasicAnimation()
    a.preferredFrameRateRange = CAFrameRateRange(minimum: 90, maximum: 10)
    r.record("stored", range(a.preferredFrameRateRange))
}
