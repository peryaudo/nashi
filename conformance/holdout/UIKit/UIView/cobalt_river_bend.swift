// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: frame_write_scale
@MainActor
func probe_UIKit_UIView_cobalt_river_bend(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.transform = CGAffineTransform(scaleX: 3, y: 0.75)
    let l = CALayer()
    l.bounds = v.bounds
    l.position = v.center
    l.setAffineTransform(v.transform)
    let target = CGRect(x: 20, y: 35, width: 80, height: 150)
    v.frame = target
    l.frame = target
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
    r.record("bareFrame", l.frame)
    r.record("bareBounds", l.bounds)
    r.record("barePosition", l.position)
}
