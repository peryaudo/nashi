// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_animated_replace(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
    window.addSubview(v)
    window.isHidden = false
    defer { window.isHidden = true }
    window.layoutIfNeeded()
    let child = UIView(frame: CGRect(x: 50, y: 70, width: 25, height: 30))
    v.addSubview(child)
    v.setContentOffset(CGPoint(x: 0, y: 120), animated: true)
    v.setContentOffset(CGPoint(x: 40, y: 60), animated: true)
    ProbeRunLoop.run(until: { v.contentOffset == CGPoint(x: 40, y: 60) }, timeout: 0.75)
    r.record("offset", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    r.record("bounds", [v.bounds.origin.x, v.bounds.origin.y].map(Double.init), as: .geometry)
    let converted = child.convert(child.bounds, to: window)
    r.record("converted", [converted.origin.x, converted.origin.y, converted.size.width, converted.size.height].map(Double.init), as: .geometry)
}
