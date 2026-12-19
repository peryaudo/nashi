// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: frame_write_scale
@MainActor
func probe_UIKit_UIView_cobalt_river_bend(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    func pointValues(_ value: CGPoint) -> [Double] {
        [Double(value.x), Double(value.y)]
    }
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
    r.record("frame", rectValues(v.frame))
    r.record("bounds", rectValues(v.bounds))
    r.record("center", pointValues(v.center))
    r.record("position", pointValues(v.layer.position))
    r.record("layerFrame", rectValues(v.layer.frame))
    r.record("layerBounds", rectValues(v.layer.bounds))
    r.record("anchor", pointValues(v.layer.anchorPoint))
    let t = v.transform
    r.record("transform", [t.a,t.b,t.c,t.d,t.tx,t.ty].map { Double($0) })
    let affine = v.layer.affineTransform()
    r.record("layerTransform", [affine.a,affine.b,affine.c,affine.d,affine.tx,affine.ty].map { Double($0) })
    r.record("bareFrame", rectValues(l.frame))
    r.record("bareBounds", rectValues(l.bounds))
    r.record("barePosition", pointValues(l.position))
}
