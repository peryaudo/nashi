// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_indicator_never_vertical_only_end(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let v = UIScrollView(frame: window.bounds)
    v.contentSize = CGSize(width: 402, height: 900)
    v.contentInsetAdjustmentBehavior = .never
    window.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    v.contentOffset = CGPoint(x: 0, y: 26)
    r.snapshot("structure", v, size: v.bounds.size)
    r.record("origin", [v.bounds.origin.x, v.bounds.origin.y].map(Double.init), as: .geometry)
    let safe = v.safeAreaInsets
    r.record("safe", [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
}
