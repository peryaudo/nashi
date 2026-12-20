// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_safe_area_nested_plain_bottom_never(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let outer = UIScrollView(frame: window.bounds)
    outer.contentSize = CGSize(width: window.bounds.width, height: 1474)
    outer.contentInsetAdjustmentBehavior = .never
    let v = UIView(frame: CGRect(x: 0, y: 1294, width: window.bounds.width, height: 180))
    outer.addSubview(v)
    window.addSubview(outer)
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()

    func recordState(_ phase: String) {
        let safe = v.safeAreaInsets
        r.record(phase + "Safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
        r.record(phase + "OuterOffset", [outer.contentOffset.x, outer.contentOffset.y].map(Double.init), as: .geometry)
    }
    recordState("before")
    let end = outer.contentSize.height - outer.bounds.height
    outer.contentOffset = CGPoint(x: 0, y: end)
    recordState("end")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("endLayout")
}
