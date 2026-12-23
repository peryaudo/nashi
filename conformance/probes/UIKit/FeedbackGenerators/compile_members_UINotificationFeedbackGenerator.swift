// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_compile_members_UINotificationFeedbackGenerator(_ r: Recorder) {
    let _: (UINotificationFeedbackGenerator) -> UIFeedbackGenerator = { $0 }
    let _: (UIView) -> UINotificationFeedbackGenerator = { UINotificationFeedbackGenerator(view: $0) }
    let _: (UINotificationFeedbackGenerator, UINotificationFeedbackGenerator.FeedbackType, CGPoint) -> Void = {
        $0.notificationOccurred($1, at: $2)
    }
    r.record("compiled", true)
}
