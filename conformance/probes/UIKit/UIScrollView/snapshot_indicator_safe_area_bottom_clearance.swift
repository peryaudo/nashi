// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_indicator_safe_area_bottom_clearance(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let v = UIScrollView(frame: CGRect(x: 20, y: window.bounds.height - 400, width: window.bounds.width - 40, height: 360))
    v.contentSize = CGSize(width: 600, height: 900)
    v.contentInsetAdjustmentBehavior = .automatic
    window.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    v.contentOffset = CGPoint(x: 20, y: 35)
    r.snapshot("structure", v, size: v.bounds.size)
    let safe = v.safeAreaInsets
    let adjusted = v.adjustedContentInset
    r.record("safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
    r.record("adjusted", [adjusted.top, adjusted.left, adjusted.bottom, adjusted.right].map(Double.init), as: .geometry)
    r.record("offset", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
}
