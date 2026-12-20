// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_safe_area_pending_plain_outward_remove(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: window.bounds.width, height: 360))
    window.addSubview(parent)
    let v = UIView(frame: CGRect(x: 0, y: 0, width: window.bounds.width, height: 180))
    parent.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()

    func recordState(_ phase: String) {
        let safe = v.safeAreaInsets
        r.record(phase + "Safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
    }
    recordState("before")
    parent.frame.origin.y = 100
    recordState("moved")
    v.removeFromSuperview()
    recordState("removed")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("afterLayout")
}
