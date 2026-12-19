// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_adjusted_window_safe_height(_ r: Recorder) {
    let v = UIScrollView(frame: UIScreen.main.bounds)
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.addSubview(v)
    window.isHidden = false
    defer { window.isHidden = true }
    window.layoutIfNeeded()
    v.contentSize = CGSize(width: v.bounds.width, height: v.bounds.height - v.safeAreaInsets.top - v.safeAreaInsets.bottom)
    v.contentInset = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    r.record("safe", [v.safeAreaInsets.top, v.safeAreaInsets.left, v.safeAreaInsets.bottom, v.safeAreaInsets.right].map(Double.init), as: .geometry)
    for behavior in [UIScrollView.ContentInsetAdjustmentBehavior.automatic, .scrollableAxes, .never, .always] {
        v.contentInsetAdjustmentBehavior = behavior
        v.layoutIfNeeded()
        r.record(String(behavior.rawValue), [v.adjustedContentInset.top, v.adjustedContentInset.left, v.adjustedContentInset.bottom, v.adjustedContentInset.right].map(Double.init), as: .geometry)
    }
}
