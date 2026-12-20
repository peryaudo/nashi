// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_safe_area_view_parent_moved(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let parent = UIView(frame: window.bounds)
    let v = UIView(frame: CGRect(x: 20, y: 0, width: 100, height: 120))
    window.addSubview(parent)
    parent.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    func recordSafe(_ phase: String) {
        let safe = v.safeAreaInsets
        r.record(phase, [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
    }
    recordSafe("before")
    parent.frame.origin.y = 40
    recordSafe("moved")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordSafe("movedLayout")
    parent.frame.origin.y = 100
    recordSafe("inside")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordSafe("insideLayout")
    parent.frame.origin.y = 0
    recordSafe("returned")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordSafe("returnedLayout")
}
