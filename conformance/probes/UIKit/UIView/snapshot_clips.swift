// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_snapshot_clips(_ r: Recorder) {
    let w = UIWindow(frame: CGRect(x: 30,y: 40,width: 300,height: 400))
    w.bounds.origin = CGPoint(x: 12,y: 17)
    let root = UIView(frame: CGRect(x: 50,y: 60,width: 150,height: 180))
    let a = UIView(frame: CGRect(x: 20,y: 30,width: 70,height: 90))
    let b = UIView(frame: CGRect(x: 80,y: 50,width: 90,height: 60))
    let c = UIView(frame: CGRect(x: 9,y: 13,width: 25,height: 40))
    root.bounds.origin = CGPoint(x: 10,y: -15)
    a.bounds.origin = CGPoint(x: -8,y: 14)
    root.addSubview(a); root.addSubview(b); a.addSubview(c)
    a.clipsToBounds = true
    c.frame = CGRect(x: 50,y: 60,width: 80,height: 90)
    r.snapshot("tree",root,size:CGSize(width: 180,height: 200))
    r.record("clipsToBounds", a.clipsToBounds)
    r.record("masksToBounds", a.layer.masksToBounds)
}
