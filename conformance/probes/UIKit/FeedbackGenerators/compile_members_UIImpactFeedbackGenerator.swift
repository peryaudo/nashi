// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_compile_members_UIImpactFeedbackGenerator(_ r: Recorder) {
    let _: (UIImpactFeedbackGenerator) -> UIFeedbackGenerator = { $0 }
    let _: () -> UIImpactFeedbackGenerator = { UIImpactFeedbackGenerator() }
    let _: (UIImpactFeedbackGenerator.FeedbackStyle, UIView) -> UIImpactFeedbackGenerator = {
        UIImpactFeedbackGenerator(style: $0, view: $1)
    }
    let _: (UIView) -> UIImpactFeedbackGenerator = { UIImpactFeedbackGenerator(view: $0) }
    let _: (UIImpactFeedbackGenerator, CGFloat) -> Void = { $0.impactOccurred(intensity: $1) }
    let _: (UIImpactFeedbackGenerator, CGPoint) -> Void = { $0.impactOccurred(at: $1) }
    let _: (UIImpactFeedbackGenerator, CGFloat, CGPoint) -> Void = {
        $0.impactOccurred(intensity: $1, at: $2)
    }
    r.record("compiled", true)
}
