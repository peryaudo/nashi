// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_adjusted_frame_safe_area_transition(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let inside = window.bounds.insetBy(dx: 20, dy: 100)
    let v = UIScrollView(frame: inside)
    v.contentSize = CGSize(width: 600, height: 900)
    window.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    func recordState(_ phase: String) {
        let inset = v.adjustedContentInset
        let offset = v.contentOffset
        r.record(phase + "Inset", [inset.top, inset.left, inset.bottom, inset.right].map(Double.init), as: .geometry)
        r.record(phase + "Offset", [offset.x, offset.y].map(Double.init), as: .geometry)
    }
    recordState("inside")
    v.frame = window.bounds
    recordState("full")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("fullLayout")
    v.frame = inside
    recordState("returned")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("returnedLayout")
}
