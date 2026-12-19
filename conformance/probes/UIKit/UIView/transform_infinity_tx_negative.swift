// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_transform_infinity_tx_negative(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    func pointValues(_ value: CGPoint) -> [Double] {
        [Double(value.x), Double(value.y)]
    }
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.transform = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: -CGFloat.infinity, ty: 0)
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
