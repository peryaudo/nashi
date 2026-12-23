// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_remote_points_are_accepted_by_reports(_ r: Recorder) {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
    let impact = UIImpactFeedbackGenerator(view: view)
    let notification = UINotificationFeedbackGenerator()
    let selection = UISelectionFeedbackGenerator(view: view)
    let far = CGPoint(x: 1_000_000, y: -1_000_000)
    impact.impactOccurred(at: far)
    r.record("impact", true)
    notification.notificationOccurred(.success, at: far)
    r.record("notification", true)
    selection.selectionChanged(at: far)
    r.record("selection", true)
}
