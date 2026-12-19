// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: convert_rect_nil
@MainActor
func probe_UIKit_UIView_silent_snowy_ridge(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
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
    let input = CGRect(x: 17,y: 23,width: 41,height: 29)
    for (i,v) in [root,c].enumerated() {
        r.record("detachedTo"+String(i),rectValues(v.convert(input,to:nil)))
        r.record("detachedFrom"+String(i),rectValues(v.convert(input,from:nil)))
    }
    w.addSubview(root)
    for (i,v) in [w,root,c].enumerated() {
        r.record("attachedTo"+String(i),rectValues(v.convert(input,to:nil)))
        r.record("attachedFrom"+String(i),rectValues(v.convert(input,from:nil)))
        r.record("layerTo"+String(i),rectValues(v.layer.convert(input,to:nil)))
        r.record("layerFrom"+String(i),rectValues(v.layer.convert(input,from:nil)))
    }
}
