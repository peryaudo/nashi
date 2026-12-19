// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: center_anchor_offset
@MainActor
func probe_UIKit_UIView_spring_rain_song(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.layer.anchorPoint = CGPoint(x: 0.2, y: 0.6)
    r.record("initial", [v.center, v.layer.position])
    v.center = CGPoint(x: 40, y: 90)
    r.record("moved", [v.center, v.layer.position])
    r.record("frameMoved", v.frame)
    v.frame = CGRect(x: 17, y: 29, width: 65, height: 85)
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
