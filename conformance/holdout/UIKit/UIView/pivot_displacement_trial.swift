// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_pivot_displacement_trial(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    func point(_ p: CGPoint) -> [Double] { [Double(p.x), Double(p.y)] }
    func rect(_ q: CGRect) -> [Double] {
        [Double(q.origin.x), Double(q.origin.y), Double(q.width), Double(q.height)]
    }
    func record(_ stage: String) {
        r.record(stage + "ViewAnchor", point(v.anchorPoint))
        r.record(stage + "LayerAnchor", point(v.layer.anchorPoint))
        r.record(stage + "Frame", rect(v.frame))
        r.record(stage + "Bounds", rect(v.bounds))
        r.record(stage + "Center", point(v.center))
        r.record(stage + "LayerFrame", rect(v.layer.frame))
        r.record(stage + "LayerBounds", rect(v.layer.bounds))
        r.record(stage + "LayerPosition", point(v.layer.position))
    }
    record("initial")
    v.anchorPoint = CGPoint(x: 0.1, y: 0.9)
    record("view")
    v.layer.anchorPoint = CGPoint(x: 0.65, y: 0.25)
    record("layer")
}
