// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_unusual_strength_amounts_are_tolerated(_ r: Recorder) {
    let generator = UIImpactFeedbackGenerator(style: .soft)
    let amounts: [(String, CGFloat)] = [
        ("negative_zero", -0.0), ("quarter", 0.25), ("hundred", 100),
        ("huge", CGFloat.greatestFiniteMagnitude), ("negative_infinity", -CGFloat.infinity),
    ]
    for (name, amount) in amounts {
        generator.impactOccurred(intensity: amount)
        r.record(name, true)
    }
}
