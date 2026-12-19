// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_transform_reset_perspective(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.layer.transform = CATransform3DIdentity
    var p = v.layer.transform
    p.m34 = -0.02
    v.layer.transform = p
    v.transform = CGAffineTransform(scaleX: 2, y: 3)
    let t = v.layer.transform
    r.record("matrix",[t.m11,t.m12,t.m13,t.m14,t.m21,t.m22,t.m23,t.m24,t.m31,t.m32,t.m33,t.m34,t.m41,t.m42,t.m43,t.m44].map { Double($0) })
}
