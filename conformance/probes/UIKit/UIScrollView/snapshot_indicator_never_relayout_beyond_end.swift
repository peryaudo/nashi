// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_indicator_never_relayout_beyond_end(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let v = UIScrollView(frame: window.bounds)
    v.contentSize = CGSize(width: 600, height: 900)
    v.contentInsetAdjustmentBehavior = .never
    window.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    v.contentOffset = CGPoint(x: 20, y: 35)
    r.record("requested", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    r.snapshot("first", v, size: v.bounds.size)
    r.record("firstOrigin", [v.bounds.origin.x, v.bounds.origin.y].map(Double.init), as: .geometry)
    v.setNeedsLayout()
    r.snapshot("second", v, size: v.bounds.size)
    r.record("secondOrigin", [v.bounds.origin.x, v.bounds.origin.y].map(Double.init), as: .geometry)
}
