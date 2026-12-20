// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_adjusted_entry_offset(_ r: Recorder) {
    let v = UIScrollView(frame: UIScreen.main.bounds)
    v.contentSize = CGSize(width: 600, height: 900)
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.addSubview(v)
    window.isHidden = false
    defer { window.isHidden = true }
    window.layoutIfNeeded()
    r.record("entry", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.contentInsetAdjustmentBehavior = .never
    v.layoutIfNeeded()
    r.record("never", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.contentInsetAdjustmentBehavior = .automatic
    v.layoutIfNeeded()
    r.record("automatic", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    r.record("safe", [v.safeAreaInsets.top, v.safeAreaInsets.left, v.safeAreaInsets.bottom, v.safeAreaInsets.right].map(Double.init), as: .geometry)
}
