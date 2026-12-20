// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_adjusted_size_after_entry_reduce(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let v = UIScrollView(frame: window.bounds)
    window.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    v.contentSize = CGSize(width: 40, height: 900)
    window.layoutIfNeeded()
    v.layoutIfNeeded()

    func recordState(_ phase: String) {
        let inset = v.adjustedContentInset
        let offset = v.contentOffset
        r.record(phase + "Inset", [inset.top, inset.left, inset.bottom, inset.right].map(Double.init), as: .geometry)
        r.record(phase + "Offset", [offset.x, offset.y].map(Double.init), as: .geometry)
    }
    recordState("before")
    v.contentSize = CGSize(width: 40, height: 50)
    recordState("small")
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("smallLayout")
}
