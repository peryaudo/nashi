// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_intensity_outside_range_returns(_ r: Recorder) {
    let generator = UIImpactFeedbackGenerator(style: .medium)
    generator.impactOccurred(intensity: -1)
    r.record("minus_one", true)
    generator.impactOccurred(intensity: 2)
    r.record("two", true)
    generator.impactOccurred(intensity: -1, at: CGPoint(x: 1, y: 1))
    r.record("minus_one_at", true)
    generator.impactOccurred(intensity: 2, at: CGPoint(x: 1, y: 1))
    r.record("two_at", true)
}
