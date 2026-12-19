// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: bounds_setter
@MainActor
func probe_UIKit_UIView_birch_evening_trail(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 120, height: 70))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.bounds = CGRect(x: -30, y: 25, width: 50, height: 100)
    r.record("frame", v.frame)
    r.record("bounds", v.bounds)
    r.record("center", v.center)
    r.record("position", v.layer.position)
    r.record("layerFrame", v.layer.frame)
    r.record("layerBounds", v.layer.bounds)
    r.record("anchor", v.layer.anchorPoint)
    let t = v.transform
    r.record("transform", [t.a,t.b,t.c,t.d,t.tx,t.ty])
    let l = v.layer.affineTransform()
    r.record("layerTransform", [l.a,l.b,l.c,l.d,l.tx,l.ty])
}
