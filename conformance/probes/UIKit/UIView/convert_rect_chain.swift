// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_convert_rect_chain(_ r: Recorder) {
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
    w.addSubview(root)
    a.transform = CGAffineTransform(rotationAngle: .pi/6)
    c.transform = CGAffineTransform(scaleX: 2,y: 3)
    let input = CGRect(x: 17,y: 23,width: 31,height: 19)
    let pairs = [(a,b),(a,root),(c,root)]
    for (i,p) in pairs.enumerated() {
        r.record("to"+String(i),rectValues(p.0.convert(input,to:p.1)))
        r.record("from"+String(i),rectValues(p.0.convert(input,from:p.1)))
        r.record("layerTo"+String(i),rectValues(p.0.layer.convert(input,to:p.1.layer)))
        r.record("layerFrom"+String(i),rectValues(p.0.layer.convert(input,from:p.1.layer)))
    }
}
