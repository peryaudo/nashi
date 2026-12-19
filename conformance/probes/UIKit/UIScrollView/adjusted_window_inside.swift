// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_adjusted_window_inside(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 40, y: 120, width: 200, height: 300))
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.addSubview(v)
    window.isHidden = false
    defer { window.isHidden = true }
    window.layoutIfNeeded()
    v.contentInset = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    v.contentInsetAdjustmentBehavior = .always
    r.record("safe", [v.safeAreaInsets.top, v.safeAreaInsets.left, v.safeAreaInsets.bottom, v.safeAreaInsets.right].map(Double.init), as: .geometry)
    r.record("adjusted", [v.adjustedContentInset.top, v.adjustedContentInset.left, v.adjustedContentInset.bottom, v.adjustedContentInset.right].map(Double.init), as: .geometry)
}
