// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: transform_setter
@MainActor
func probe_UIKit_UIView_birch_summer_trail(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    func pointValues(_ value: CGPoint) -> [Double] {
        [Double(value.x), Double(value.y)]
    }
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 120, height: 70))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.transform = CGAffineTransform(a: 2, b: 0.25, c: 0.5, d: 1, tx: 12, ty: -18)
    r.record("frame", rectValues(v.frame))
    r.record("bounds", rectValues(v.bounds))
    r.record("center", pointValues(v.center))
    r.record("position", pointValues(v.layer.position))
    r.record("layerFrame", rectValues(v.layer.frame))
    r.record("layerBounds", rectValues(v.layer.bounds))
    r.record("anchor", pointValues(v.layer.anchorPoint))
    let t = v.transform
    r.record("transform", [t.a,t.b,t.c,t.d,t.tx,t.ty].map { Double($0) })
    let l = v.layer.affineTransform()
    r.record("layerTransform", [l.a,l.b,l.c,l.d,l.tx,l.ty].map { Double($0) })
}
