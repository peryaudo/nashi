// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_safe_area_nested_plain_automatic(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let outer = UIScrollView(frame: window.bounds)
    outer.contentSize = CGSize(width: window.bounds.width, height: window.bounds.height + 600)
    outer.contentInsetAdjustmentBehavior = .automatic
    let v = UIView(frame: CGRect(x: 0, y: 0, width: window.bounds.width, height: 180))
    outer.addSubview(v)

    func recordState(_ phase: String) {
        let safe = v.safeAreaInsets
        r.record(phase + "Safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
        r.record(phase + "OuterOffset", [outer.contentOffset.x, outer.contentOffset.y].map(Double.init), as: .geometry)
    }
    window.addSubview(outer)
    recordState("entry")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("entryLayout")
    outer.contentOffset = .zero
    recordState("zero")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("zeroLayout")
    outer.contentOffset = CGPoint(x: 0, y: 100)
    recordState("further")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("furtherLayout")
    let end = outer.contentSize.height - outer.bounds.height + outer.adjustedContentInset.bottom
    outer.contentOffset = CGPoint(x: 0, y: end)
    recordState("end")
    window.layoutIfNeeded()
    outer.layoutIfNeeded()
    v.layoutIfNeeded()
    recordState("endLayout")
}
