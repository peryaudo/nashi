// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_events_at_points_without_view(_ r: Recorder) {
    let impact = UIImpactFeedbackGenerator(style: .soft)
    let notification = UINotificationFeedbackGenerator()
    let selection = UISelectionFeedbackGenerator()
    let point = CGPoint(x: 12, y: 34)
    impact.impactOccurred(at: point)
    impact.impactOccurred(intensity: 0.3, at: point)
    r.record("impact", true)
    notification.notificationOccurred(.error, at: point)
    r.record("notification", true)
    selection.selectionChanged(at: point)
    r.record("selection", true)
    r.record("views_nil", impact.view == nil && notification.view == nil && selection.view == nil)
}
