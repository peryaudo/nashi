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
func probe_UIKit_FeedbackGenerators_events_leave_view_structure_alone(_ r: Recorder) {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    view.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
    let child = UIView(frame: CGRect(x: 5, y: 5, width: 10, height: 10))
    child.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    view.addSubview(child)
    r.record("subviews_before", view.subviews.count)
    r.record("sublayers_before", view.layer.sublayers?.count ?? 0)
    reportAll(on: view)
    ProbeRunLoop.turn(3)
    r.record("subviews_after", view.subviews.count)
    r.record("sublayers_after", view.layer.sublayers?.count ?? 0)
    r.snapshot("tree", view, size: CGSize(width: 40, height: 40))
}
