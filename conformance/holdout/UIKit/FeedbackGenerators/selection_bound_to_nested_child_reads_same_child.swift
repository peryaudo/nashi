// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_selection_bound_to_nested_child_reads_same_child(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    let outer = UIView(frame: CGRect(x: 20, y: 30, width: 200, height: 200))
    let inner = UIView(frame: CGRect(x: 4, y: 4, width: 8, height: 8))
    outer.addSubview(inner)
    window.addSubview(outer)
    let generator = UISelectionFeedbackGenerator(view: inner)
    r.record("is_inner", generator.view === inner)
    generator.prepare()
    generator.selectionChanged(at: CGPoint(x: 4, y: 4))
    r.record("still_inner", generator.view === inner)
    inner.removeFromSuperview()
    r.record("after_removal", generator.view === inner)
}
