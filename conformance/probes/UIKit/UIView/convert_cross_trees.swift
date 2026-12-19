// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_convert_cross_trees(_ r: Recorder) {
    func pointValues(_ value: CGPoint) -> [Double] {
        [Double(value.x), Double(value.y)]
    }
    let w = UIWindow(frame: CGRect(x: 30,y: 40,width: 300,height: 400))
    w.bounds.origin = CGPoint(x: 12,y: 17)
    let root = UIView(frame: CGRect(x: 50,y: 60,width: 150,height: 180))
    let a = UIView(frame: CGRect(x: 20,y: 30,width: 70,height: 90))
    let b = UIView(frame: CGRect(x: 80,y: 50,width: 90,height: 60))
    let c = UIView(frame: CGRect(x: 9,y: 13,width: 25,height: 40))
    root.bounds.origin = CGPoint(x: 10,y: -15)
    a.bounds.origin = CGPoint(x: -8,y: 14)
    root.addSubview(a); root.addSubview(b); a.addSubview(c)
    let other = UIWindow(frame: CGRect(x: 100,y: 130,width: 300,height: 400))
    let v = UIView(frame: CGRect(x: 21,y: 31,width: 50,height: 60))
    let p = CGPoint(x: 12,y: 17)
    r.record("detached",pointValues(a.convert(p,to:v)))
    r.record("detachedFrom", pointValues(a.convert(p, from: v)))
    r.record("detachedLayerTo", pointValues(a.layer.convert(p, to: v.layer)))
    r.record("detachedLayerFrom", pointValues(a.layer.convert(p, from: v.layer)))
    w.addSubview(root); other.addSubview(v)
    r.record("windows",pointValues(a.convert(p,to:v)))
    r.record("windowsFrom", pointValues(a.convert(p, from: v)))
    r.record("windowsLayerTo", pointValues(a.layer.convert(p, to: v.layer)))
    r.record("windowsLayerFrom", pointValues(a.layer.convert(p, from: v.layer)))
    r.record("self",pointValues(a.convert(p,to:a)))
    r.record("selfFrom", pointValues(a.convert(p, from: a)))
}
