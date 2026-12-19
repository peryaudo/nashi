// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: init_negative
@MainActor
func probe_UIKit_UIView_granite_foothill_pass(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 150, y: 150, width: -40, height: -60))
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
    r.record("alpha", v.alpha)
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
