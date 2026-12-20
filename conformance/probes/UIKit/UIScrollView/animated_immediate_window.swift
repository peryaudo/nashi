// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_animated_immediate_window(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
    window.addSubview(v)
    window.isHidden = false
    defer { window.isHidden = true }
    window.layoutIfNeeded()
    v.setContentOffset(CGPoint(x: 0, y: 120), animated: true)
    r.record("offset", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
}
