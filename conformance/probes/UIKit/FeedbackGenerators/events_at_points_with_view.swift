// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_events_at_points_with_view(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(view)
    let impact = UIImpactFeedbackGenerator(style: .rigid, view: view)
    let notification = UINotificationFeedbackGenerator(view: view)
    let selection = UISelectionFeedbackGenerator(view: view)
    let points = [("inside", CGPoint(x: 50, y: 50)), ("outside", CGPoint(x: -20, y: 300))]
    for (name, point) in points {
        impact.impactOccurred(at: point)
        impact.impactOccurred(intensity: 0.7, at: point)
        r.record("impact_" + name, true)
        notification.notificationOccurred(.warning, at: point)
        r.record("notification_" + name, true)
        selection.selectionChanged(at: point)
        r.record("selection_" + name, true)
    }
    r.record("view_kept", impact.view === view && notification.view === view && selection.view === view)
}
