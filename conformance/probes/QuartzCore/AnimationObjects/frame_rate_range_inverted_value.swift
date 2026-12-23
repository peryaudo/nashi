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
func probe_QuartzCore_AnimationObjects_frame_rate_range_inverted_value(_ r: Recorder) {
    r.record("range", range(CAFrameRateRange(minimum: 120, maximum: 30, preferred: 200)))
}
