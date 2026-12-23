// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_notification_and_styled_owners_forget_departed_view(_ r: Recorder) {
    var notification: UINotificationFeedbackGenerator?
    var impact: UIImpactFeedbackGenerator?
    autoreleasepool {
        let shared = UIView(frame: CGRect(x: 0, y: 0, width: 33, height: 77))
        notification = UINotificationFeedbackGenerator(view: shared)
        impact = UIImpactFeedbackGenerator(style: .soft, view: shared)
        notification?.notificationOccurred(.warning)
    }
    r.record("notification_nil", notification?.view == nil)
    r.record("impact_nil", impact?.view == nil)
}
