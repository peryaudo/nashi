// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_intensity_nonfinite_returns(_ r: Recorder) {
    let generator = UIImpactFeedbackGenerator(style: .light)
    generator.impactOccurred(intensity: CGFloat.infinity)
    r.record("infinity", true)
    generator.impactOccurred(intensity: CGFloat.nan)
    r.record("nan", true)
    generator.impactOccurred(intensity: CGFloat.nan, at: CGPoint(x: 2, y: 3))
    r.record("nan_at", true)
}
