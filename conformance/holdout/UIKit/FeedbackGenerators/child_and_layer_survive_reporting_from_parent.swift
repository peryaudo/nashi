// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_child_and_layer_survive_reporting_from_parent(_ r: Recorder) {
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 64, height: 32))
    parent.backgroundColor = UIColor(red: 1, green: 1, blue: 0, alpha: 1)
    let left = UIView(frame: CGRect(x: 0, y: 0, width: 32, height: 32))
    left.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 1)
    let right = UIView(frame: CGRect(x: 40, y: 8, width: 16, height: 16))
    parent.addSubview(left)
    parent.addSubview(right)
    let impact = UIImpactFeedbackGenerator(view: parent)
    let selection = UISelectionFeedbackGenerator(view: parent)
    impact.prepare()
    impact.impactOccurred(intensity: 0.9, at: CGPoint(x: 48, y: 16))
    selection.selectionChanged()
    ProbeRunLoop.turn(2)
    r.record("subviews", parent.subviews.count)
    r.record("sublayers", parent.layer.sublayers?.count ?? 0)
    r.samples("colors", parent, size: CGSize(width: 64, height: 32),
              points: [CGPoint(x: 16, y: 16), CGPoint(x: 36, y: 4)])
}
