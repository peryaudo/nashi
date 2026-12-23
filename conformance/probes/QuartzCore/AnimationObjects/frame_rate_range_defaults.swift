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
func probe_QuartzCore_AnimationObjects_frame_rate_range_defaults(_ r: Recorder) {
    let empty = CAFrameRateRange()
    let standard = CAFrameRateRange.default
    let fresh = CABasicAnimation().preferredFrameRateRange
    r.record("empty", range(empty))
    r.record("default", range(standard))
    r.record("animation", range(fresh))
    r.record("equal", [empty == standard, standard == fresh, empty == fresh])
}
