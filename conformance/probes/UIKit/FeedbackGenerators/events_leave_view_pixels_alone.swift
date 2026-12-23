// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
private func reportAll(on view: UIView) {
    let impact = UIImpactFeedbackGenerator(style: .heavy, view: view)
    let notification = UINotificationFeedbackGenerator(view: view)
    let selection = UISelectionFeedbackGenerator(view: view)
    impact.prepare()
    notification.prepare()
    selection.prepare()
    let point = CGPoint(x: 20, y: 20)
    impact.impactOccurred()
    impact.impactOccurred(intensity: 1, at: point)
    notification.notificationOccurred(.error)
    notification.notificationOccurred(.success, at: point)
    selection.selectionChanged()
    selection.selectionChanged(at: point)
}

@MainActor
func probe_UIKit_FeedbackGenerators_events_leave_view_pixels_alone(_ r: Recorder) {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    view.backgroundColor = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
    let points = [CGPoint(x: 10, y: 10), CGPoint(x: 20, y: 20), CGPoint(x: 30, y: 30)]
    r.samples("before", view, size: CGSize(width: 40, height: 40), points: points)
    reportAll(on: view)
    ProbeRunLoop.turn(3)
    r.samples("after", view, size: CGSize(width: 40, height: 40), points: points)
}
