// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_adjusted_visibility_nonzero_offset(_ r: Recorder) {
    let v = UIScrollView(frame: UIScreen.main.bounds)
    v.contentSize = CGSize(width: 600, height: 900)
    v.contentOffset = CGPoint(x: 20, y: 35)

    func recordState(_ key: String) {
        let inset = v.adjustedContentInset
        let offset = v.contentOffset
        r.record(key + "Inset", [inset.top, inset.left, inset.bottom, inset.right].map(Double.init), as: .geometry)
        r.record(key + "Offset", [offset.x, offset.y].map(Double.init), as: .geometry)
    }

    recordState("detached")
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    window.addSubview(v)
    recordState("entered")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("entryLayout")

    window.isHidden = true
    recordState("hidden")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("hiddenLayout")

    window.isHidden = false
    recordState("shown")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("shownLayout")
}
