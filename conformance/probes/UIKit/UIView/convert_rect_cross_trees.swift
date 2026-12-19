// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_convert_rect_cross_trees(_ r: Recorder) {
    func values(_ rect: CGRect) -> [Double] {
        [Double(rect.origin.x), Double(rect.origin.y), Double(rect.size.width), Double(rect.size.height)]
    }
    let w = UIWindow(frame: CGRect(x: 30, y: 40, width: 300, height: 400))
    let other = UIWindow(frame: CGRect(x: 100, y: 130, width: 300, height: 400))
    w.bounds.origin = CGPoint(x: 12, y: 17)
    other.bounds.origin = CGPoint(x: 4, y: 9)
    let root = UIView(frame: CGRect(x: 50, y: 60, width: 150, height: 180))
    let a = UIView(frame: CGRect(x: 20, y: 30, width: 70, height: 90))
    let b = UIView(frame: CGRect(x: 21, y: 31, width: 50, height: 60))
    root.bounds.origin = CGPoint(x: 10, y: -15)
    a.bounds.origin = CGPoint(x: -8, y: 14)
    root.addSubview(a)
    let rect = CGRect(x: 12, y: 17, width: 23, height: 37)
    func observe(_ state: String) {
        r.record(state + "To", values(a.convert(rect, to: b)))
        r.record(state + "From", values(a.convert(rect, from: b)))
        r.record(state + "LayerTo", values(a.layer.convert(rect, to: b.layer)))
        r.record(state + "LayerFrom", values(a.layer.convert(rect, from: b.layer)))
    }
    observe("detached")
    w.addSubview(root)
    other.addSubview(b)
    observe("windows")
    r.record("selfTo", values(a.convert(rect, to: a)))
    r.record("selfFrom", values(a.convert(rect, from: a)))
}
