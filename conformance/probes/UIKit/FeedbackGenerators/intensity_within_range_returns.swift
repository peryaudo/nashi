// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_intensity_within_range_returns(_ r: Recorder) {
    let generator = UIImpactFeedbackGenerator(style: .heavy)
    generator.impactOccurred(intensity: 0)
    r.record("zero", true)
    generator.impactOccurred(intensity: 0.5)
    r.record("half", true)
    generator.impactOccurred(intensity: 1)
    r.record("one", true)
}
