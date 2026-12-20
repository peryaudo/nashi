// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_safe_area_scroll_partial_bottom(_ r: Recorder) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.isHidden = false
    defer { window.isHidden = true }
    let v = UIScrollView(frame: CGRect(x: 20, y: window.bounds.height - 100, width: 100, height: 80))
    window.addSubview(v)
    window.layoutIfNeeded()
    v.layoutIfNeeded()
    func recordSafe(_ phase: String) {
        let safe = v.safeAreaInsets
        r.record(phase, [safe.top, safe.left, safe.bottom, safe.right].map(Double.init), as: .geometry)
    }
    recordSafe("safe")
}
