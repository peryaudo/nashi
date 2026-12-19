// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: init_negative
@MainActor
func probe_UIKit_UIView_granite_foothill_pass(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    func pointValues(_ value: CGPoint) -> [Double] {
        [Double(value.x), Double(value.y)]
    }
    let v = UIView(frame: CGRect(x: 150, y: 150, width: -40, height: -60))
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
    r.record("alpha", Double(v.alpha))
    r.record("opacity", v.layer.opacity)
    r.record("hidden", v.isHidden)
    r.record("clips", v.clipsToBounds)
    r.record("layerHidden", v.layer.isHidden)
    r.record("masks", v.layer.masksToBounds)
    r.record("backgroundNil", v.backgroundColor == nil)
    r.record("layerBackgroundNil", v.layer.backgroundColor == nil)
    r.record("tag", v.tag)
    r.record("subviews", v.subviews.count)
    r.record("sublayers", v.layer.sublayers?.count)
    r.record("superviewNil", v.superview == nil)
    r.record("windowNil", v.window == nil)
    r.record("layerIdentity", v.layer === v.layer)
    r.record("delegate", v.layer.delegate === v)
}
