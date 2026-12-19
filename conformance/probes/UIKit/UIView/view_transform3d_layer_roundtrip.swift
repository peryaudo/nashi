// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_view_transform3d_layer_roundtrip(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    func matrix(_ t: CATransform3D) -> [Double] {
        [t.m11,t.m12,t.m13,t.m14,t.m21,t.m22,t.m23,t.m24,t.m31,t.m32,t.m33,t.m34,t.m41,t.m42,t.m43,t.m44].map { Double($0) }
    }
    func rect(_ q: CGRect) -> [Double] {
        [Double(q.origin.x), Double(q.origin.y), Double(q.width), Double(q.height)]
    }
    func record(_ stage: String) {
        r.record(stage + "ViewTransform", matrix(v.transform3D))
        r.record(stage + "LayerTransform", matrix(v.layer.transform))
        r.record(stage + "Frame", rect(v.frame))
        r.record(stage + "Bounds", rect(v.bounds))
        r.record(stage + "Center", [Double(v.center.x), Double(v.center.y)])
        r.record(stage + "LayerFrame", rect(v.layer.frame))
        r.record(stage + "LayerBounds", rect(v.layer.bounds))
        r.record(stage + "LayerPosition", [Double(v.layer.position.x), Double(v.layer.position.y)])
    }
    record("initial")
    var t = CATransform3DMakeRotation(0.4, 0, 1, 0)
    t.m34 = -0.002
    v.transform3D = t
    record("view")
    t = CATransform3DMakeRotation(-0.3, 1, 0, 0)
    t.m34 = -0.003
    v.layer.transform = t
    record("layer")
}
