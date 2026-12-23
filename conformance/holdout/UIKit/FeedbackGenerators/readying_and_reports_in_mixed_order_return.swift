// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_readying_and_reports_in_mixed_order_return(_ r: Recorder) {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 90, height: 45))
    let notification = UINotificationFeedbackGenerator(view: view)
    let selection = UISelectionFeedbackGenerator()
    notification.notificationOccurred(.error)
    notification.prepare()
    notification.prepare()
    notification.prepare()
    notification.notificationOccurred(.warning)
    r.record("notification", true)
    selection.prepare()
    for _ in 0..<12 {
        selection.selectionChanged()
    }
    selection.prepare()
    r.record("selection", true)
}
