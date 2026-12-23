// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_view_released_reads_nil(_ r: Recorder) {
    var plain: UIImpactFeedbackGenerator?
    var styled: UIImpactFeedbackGenerator?
    var selection: UISelectionFeedbackGenerator?
    autoreleasepool {
        let first = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        let second = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        let third = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        plain = UIImpactFeedbackGenerator(view: first)
        styled = UIImpactFeedbackGenerator(style: .heavy, view: second)
        selection = UISelectionFeedbackGenerator(view: third)
    }
    r.record("view_init", plain?.view == nil)
    r.record("style_view_init", styled?.view == nil)
    r.record("selection", selection?.view == nil)
}
